#!/usr/bin/env bash
# Fetch published feedback on a pull request into one directory.
#
# Usage: fetch-pr-feedback.sh <pr-number-or-url> [--repo [host/]owner/name] [--out dir | --check | --pr-only]
#
# --check fetches the same data and prints its fingerprint without writing files.
# --pr-only prints the PR metadata without fetching commits or feedback.
# Without --out, write to a new private temporary directory. An explicit output
# directory must be new or an empty private directory owned by the current user.
#
# Writes:
#   pr.json             PR metadata, live base commit, linked issue URLs, commits
#   threads.json        published review threads (resolved ones too), with comment URLs
#   issue-comments.json conversation-tab comments (bot summaries live here)
#   reviews.json        review-level bodies (Copilot's overview, Qodo's header)
#   digest.md           feedback with original comment Markdown, one block per thread
#   summary-findings.txt numbered findings inside summary comments, with their current number
#   fingerprint.json    fingerprint of PR context and published feedback
#
# With a bare number, use the checkout's only remote or a configured gh default.
# Needs gh (authenticated) and jq, plus git for checkout lookup and shasum for full fetches and --check.
set -euo pipefail

die() { printf '%s\n' "$*" >&2; exit 2; }

pr=""
repo=""
out=""
mode=full
while [ $# -gt 0 ]; do
	case "$1" in
		--repo|--out)
			[ "$#" -ge 2 ] && [[ -n "$2" && "$2" != --* ]] || die "$1 needs a value"
			if [ "$1" = --repo ]; then repo="$2"; else out="$2"; fi
			shift 2 ;;
		--check|--pr-only)
			[[ "$mode" = full || "$mode" = "$1" ]] || die 'Use either --check or --pr-only'
			mode="$1"; shift ;;
		-h|--help) sed -n '2,21p' "$0"; exit 0 ;;
		-*) die "Unknown option: $1" ;;
		*) [ -z "$pr" ] || die 'Pass one pull request'; pr="$1"; shift ;;
	esac
done
if [ "$mode" != full ] && [ -n "$out" ]; then die "Use either $mode or --out"; fi

host_pattern='[A-Za-z0-9][A-Za-z0-9.-]*'
owner_pattern='[A-Za-z0-9_][A-Za-z0-9_.-]*'
name_pattern='[A-Za-z0-9_.-]+'
pull_url_pattern="^https://($host_pattern)/($owner_pattern)/($name_pattern)/pull/([1-9][0-9]*)([/?#].*)?$"
repo_pattern="^($host_pattern)/($owner_pattern)/($name_pattern)$"
hostless_repo_pattern="^$owner_pattern/$name_pattern$"
url_repo=""
if [[ "$pr" =~ $pull_url_pattern ]]; then
	url_repo="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}/${BASH_REMATCH[3]}"
	pr="${BASH_REMATCH[4]}"
elif ! [[ "$pr" =~ ^[1-9][0-9]*$ ]]; then
	die 'Pass a PR number or an HTTPS pull request URL (see --help)'
fi

command -v gh >/dev/null || die 'Install GitHub CLI to fetch PR feedback.'
command -v jq >/dev/null || die 'Install jq to fetch PR feedback.'
if [ "$mode" != --pr-only ]; then
	command -v shasum >/dev/null || die 'Install shasum to fingerprint PR feedback.'
fi

if [ -z "$repo" ]; then
	if [ -n "$url_repo" ]; then
		repo="$url_repo"
	else
		command -v git >/dev/null || die 'Install Git for checkout lookup, or pass a PR URL or --repo.'
		remotes="$(git remote 2>/dev/null)" || die 'Pass a PR URL or --repo outside a GitHub checkout'
		# Resolve the checkout across authenticated hosts before falling back to
		# GH_HOST for accounts configured only through the environment.
		case "$remotes" in
			'') die 'Pass a PR URL or --repo outside a GitHub checkout' ;;
			*$'\n'*)
					checkout_host=""
					default_repo="$(GH_HOST= gh repo set-default --view 2>/dev/null)" || default_repo=""
					if [ -z "$default_repo" ] && [ -n "${GH_HOST:-}" ]; then
						checkout_host="$GH_HOST"
						default_repo="$(gh repo set-default --view 2>/dev/null)" || default_repo=""
					fi
				[ -n "$default_repo" ] || die 'Multiple Git remotes and no GitHub CLI default. Pass a PR URL or --repo.'
					pr_url="$(GH_HOST="$checkout_host" GH_REPO= gh pr view "$pr" --json url --jq .url)" || die 'Could not resolve the PR using the GitHub CLI default. Pass a PR URL or --repo.'
				[[ "$pr_url" =~ $pull_url_pattern && "${BASH_REMATCH[4]}" = "$pr" ]] || die 'Could not confirm the PR URL from GitHub CLI.'
				repo="${BASH_REMATCH[1]}/${BASH_REMATCH[2]}/${BASH_REMATCH[3]}" ;;
			*)
					if [ -n "${GH_HOST:-}" ]; then
						repo="$(GH_HOST= GH_REPO= gh repo view --json url --jq .url 2>/dev/null)" || repo=""
					fi
					if [ -z "$repo" ]; then
						repo="$(GH_REPO= gh repo view --json url --jq .url)" || die 'Could not resolve the checkout repository. Pass a PR URL or --repo.'
					fi
				repo="${repo#https://}" ;;
		esac
	fi
elif ! [[ "$repo" =~ $repo_pattern ]]; then
	[[ "$repo" =~ $hostless_repo_pattern ]] || die 'Use [host/]owner/name for --repo'
	case "${repo##*/}" in .|..) die 'Use a GitHub repository name';; esac
	if [ -n "$url_repo" ]; then
		repo="${url_repo%%/*}/$repo"
	else
		repo="$(gh repo view "$repo" --json url --jq .url)" || die 'Could not resolve --repo. Pass host/owner/name to select a host.'
		repo="${repo#https://}"
	fi
fi
[[ "$repo" =~ $repo_pattern ]] || die 'Use [host/]owner/name for --repo'
host="${BASH_REMATCH[1]}"; owner="${BASH_REMATCH[2]}"; name="${BASH_REMATCH[3]}"
case "$name" in .|..) die 'Use a GitHub repository name';; esac
if [ -n "$url_repo" ]; then
	shopt -s nocasematch
	[[ "$url_repo" = "$repo" ]] || die 'The PR URL and --repo refer to different repositories'
	shopt -u nocasematch
fi

fetch_pr_context() {
	local response
	# GitHub caps linked issues at ten per PR. Keep the page flag to detect
	# an incomplete list.
	# https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/linking-a-pull-request-to-an-issue
	response="$(gh api graphql --hostname "$host" -f query='
query($owner: String!, $name: String!, $pr: Int!) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $pr) {
      number title body url state
      author { login ... on User { id name } }
      baseRefName baseRefOid
      baseRef { target { oid } }
      headRefName headRefOid
      headRepository { id name nameWithOwner }
      headRepositoryOwner { id login ... on User { name } }
      closingIssuesReferences(first: 10) {
        nodes { url }
        pageInfo { hasNextPage }
      }
    }
  }
}' -f owner="$owner" -f name="$name" -F pr="$pr")" || return
	jq -es --arg pr "$pr" '
		def nonempty_string: type == "string" and length > 0;
		if length == 1 then .[0].data.repository.pullRequest else null end
		| if . == null then error("Pull request metadata is unavailable")
		  elif (.number | tostring) != $pr
			or any(.url, .title, .state, .baseRefName, .baseRefOid, .headRefName, .headRefOid; nonempty_string | not)
			or (.body | type) != "string"
		  then error("Incomplete pull request metadata. Run it again.") else . end
		| .liveBaseRefOid = .baseRef.target.oid
		| .linkedIssueUrls = (
			.closingIssuesReferences
			| if .pageInfo.hasNextPage == false and (.nodes | type == "array" and all(.[]; .url | type == "string" and length > 0))
			  then [.nodes[].url] | sort else null end
		)
		| del(.baseRef, .closingIssuesReferences)
	' <<< "$response"
}

if [ "$mode" = --pr-only ]; then
	fetch_pr_context
	exit
fi

fetch_pr() {
	# Use GitHub's maximum page size for paginated connections.
	{
		printf '%s\n' "$1"
		gh api graphql --hostname "$host" --paginate -f query='
query($owner: String!, $name: String!, $pr: Int!, $endCursor: String) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $pr) {
      baseRefOid headRefOid
      commits(first: 100, after: $endCursor) {
        totalCount
        pageInfo { hasNextPage endCursor }
        nodes { commit {
          oid messageHeadline messageBody committedDate authoredDate
          authors(first: 100) { nodes { name email user { id login } } }
        } }
      }
    }
  }
}' -f owner="$owner" -f name="$name" -F pr="$pr"
	} | jq -es '
		.[0] as $context
		| [.[1:][] | .data.repository.pullRequest] as $pages
		| if any($pages[]; .baseRefOid != $context.baseRefOid or .headRefOid != $context.headRefOid)
		  then error("Pull request changed during the fetch. Run it again.") else . end
		| [$pages[].commits.nodes[].commit | .authors |= [.nodes[] | {name, email, id: (.user.id // ""), login: (.user.login // "")}]] as $commits
		| ($commits | length) as $count
		| if $pages[-1].commits.pageInfo.hasNextPage != false or any($pages[]; .commits.totalCount != $count)
			or ($commits | unique_by(.oid) | length) != $count
		  then error("Incomplete PR commit history. Run it again.")
		  else $context + {commits: $commits} end
	'
}

verify_pr_context() {
	local current
	current="$(fetch_pr_context)" || return
	printf '%s\n' "$1" "$current" | jq -es '
		if length == 2 and .[0] == .[1] then true
		else error("Pull request changed during the fetch. Run it again.") end
	' >/dev/null
}

thread_comment_fragment='fragment ThreadComment on PullRequestReviewComment {
  id databaseId: fullDatabaseId url author { login __typename } body createdAt updatedAt state
}'

fetch_thread_comments() {
	gh api graphql --hostname "$host" --paginate -f query="
query(\$id: ID!, \$endCursor: String) {
  node(id: \$id) {
    ... on PullRequestReviewThread {
      comments(first: 100, after: \$endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes { ...ThreadComment }
      }
    }
  }
}
$thread_comment_fragment" -f id="$1" \
		| jq -es '
			[.[].data.node.comments] as $pages
			| if $pages[-1].pageInfo.hasNextPage != false or any($pages[]; (.nodes | type) != "array")
			  then error("Incomplete PR review thread comments. Run it again.")
			  else [$pages[].nodes[]] end
		'
}

fetch_threads() {
	local threads thread_id comments
	# Cap nested comments at 50 to limit the initial response size.
	# Fetch the full comment history separately for longer threads.
	threads="$(gh api graphql --hostname "$host" --paginate -f query="
query(\$owner: String!, \$name: String!, \$pr: Int!, \$endCursor: String) {
  repository(owner: \$owner, name: \$name) {
    pullRequest(number: \$pr) {
      reviewThreads(first: 100, after: \$endCursor) {
        totalCount
        pageInfo { hasNextPage endCursor }
        nodes {
          id isResolved isOutdated path line originalLine
          comments(first: 50) {
            totalCount
            nodes { ...ThreadComment }
          }
        }
      }
    }
  }
}
$thread_comment_fragment" -f owner="$owner" -f name="$name" -F pr="$pr" \
		| jq -es '
			[.[].data.repository.pullRequest.reviewThreads] as $pages
			| [$pages[].nodes[]?] as $threads
			| ($threads | length) as $count
			| if $pages[-1].pageInfo.hasNextPage != false
				or any($pages[]; (.nodes | type) != "array" or .totalCount != $count)
				or any($threads[]; (.id | type) != "string")
				or ($threads | unique_by(.id) | length) != $count
			  then error("Incomplete PR review threads. Run it again.")
			  else $threads end
		')" || return
	while IFS= read -r thread_id; do
		[ -n "$thread_id" ] || continue
		comments="$(fetch_thread_comments "$thread_id")" || return
		threads="$(printf '%s\n' "$threads" "$comments" | jq -s --arg id "$thread_id" '
			.[1] as $comments | .[0] | map(if .id == $id then .comments.nodes = $comments else . end)
		')" || return
	done <<< "$(jq -r '.[] | select(.comments.totalCount > (.comments.nodes | length)) | .id' <<< "$threads")"
	# Validate the comments before discarding unpublished ones.
	jq -e '
		if any(.[]; (.comments.nodes | type) != "array"
			or any(.comments.nodes[]; (.id | type) != "string"
				or (.state != "PENDING" and .state != "SUBMITTED"))
			or .comments.totalCount != (.comments.nodes | length)
			or .comments.totalCount != (.comments.nodes | unique_by(.id) | length))
		then error("Incomplete PR review thread comments. Run it again.")
		else map(
			.comments.nodes |= map(select(.state == "SUBMITTED") | del(.state))
			| select(.comments.nodes | length > 0)
			| del(.comments.totalCount)
		) end
	' <<< "$threads"
}

fetch_issue_comments() {
	local pages
	pages="$(gh api --hostname "$host" --paginate "repos/$owner/$name/issues/$pr/comments")" || return
	jq -es '
		if length == 0 or any(.[]; type != "array")
		then error("Incomplete PR conversation comments. Run it again.")
		else add end
	' <<< "$pages"
}

fetch_reviews() {
	local pages
	pages="$(gh api --hostname "$host" --paginate "repos/$owner/$name/pulls/$pr/reviews")" || return
	jq -es '
		if length == 0 or any(.[]; type != "array")
		then error("Incomplete PR reviews. Run it again.")
		else add | map(select(.state != "PENDING")) end
	' <<< "$pages"
}

fingerprint() {
	local hash
	hash="$(jq -cesS '
		def feedback_body: {id, html_url, body, user: (.user | {id, login, type}), author_association};
		if length != 4 then error("Incomplete PR snapshot") else
			[.[0], (.[1] | sort_by(.id) | map(.comments.nodes |= sort_by(.id))),
			(.[2] | map(feedback_body + {created_at}) | sort_by(.id)),
			(.[3] | map(feedback_body + {state, submitted_at, commit_id}) | sort_by(.id))]
		end
	' | shasum -a 256)" || return
	printf '{"sha256":"%s"}\n' "${hash%% *}"
}

fetch_snapshot() {
	local context details threads issue_comments reviews initial_hash
	local current_threads current_issue_comments current_reviews current_hash
	context="$(fetch_pr_context)" || return
	details="$(fetch_pr "$context")" || return
	threads="$(fetch_threads)" || return
	issue_comments="$(fetch_issue_comments)" || return
	reviews="$(fetch_reviews)" || return
	initial_hash="$(printf '%s\n' "$details" "$threads" "$issue_comments" "$reviews" | fingerprint)" || return

	# In reverse order, each feedback source brackets the end of the first read.
	current_reviews="$(fetch_reviews)" || return
	current_issue_comments="$(fetch_issue_comments)" || return
	current_threads="$(fetch_threads)" || return
	verify_pr_context "$context" || return
	current_hash="$(printf '%s\n' "$details" "$current_threads" "$current_issue_comments" "$current_reviews" | fingerprint)" || return
	[ "$initial_hash" = "$current_hash" ] || die 'Review feedback changed during the fetch. Run it again.'

	printf '%s\n' "$details" "$threads" "$issue_comments" "$reviews" "$initial_hash" | jq -ces '
		{pr: .[0], threads: .[1], issue_comments: .[2], reviews: .[3], fingerprint: .[4]}
	'
}

if [ "$mode" = --check ]; then
	snapshot="$(fetch_snapshot)"
	jq -ce '.fingerprint' <<< "$snapshot"
	exit 0
fi

umask 077
temporary_out=
if [ -z "$out" ]; then
	out="$(mktemp -d "${TMPDIR:-/tmp}/pr-feedback.XXXXXXXX")"
	temporary_out="$out"
else
	case "$out" in /*) ;; *) out="$PWD/$out" ;; esac
	while [[ "$out" != / && "$out" = */ ]]; do out="${out%/}"; done
	[ ! -L "$out" ] || die 'Output directory must not be a symlink'
	mkdir -p "$out"
	mode="$(stat -f '%Lp' "$out" 2>/dev/null)" || mode="$(stat -c '%a' "$out")"
	[ -O "$out" ] && (( (8#$mode & 077) == 0 )) || die 'Output directory must be private and owned by you'
	shopt -s dotglob nullglob
	entries=("$out"/*)
	shopt -u dotglob nullglob
	[ "${#entries[@]}" -eq 0 ] || die 'Use a fresh output directory for each fetch'
fi
if [ "$(uname -s)" = Darwin ]; then
	# macOS grants access through ACLs even when the POSIX mode is 0700.
	acl="$(LC_ALL=C ls -ldeq "$out")" || die 'Could not check output directory permissions'
	if grep -Eq '^[[:space:]]+[0-9]+: .* allow ' <<< "$acl"; then
		die 'Output directory has an access-granting ACL. Choose a private directory without it.'
	fi
fi
set -o noclobber

snapshot="$(fetch_snapshot)" || {
	fetch_status=$?
	if [ -n "$temporary_out" ]; then
		rmdir "$temporary_out" || true
	fi
	exit "$fetch_status"
}
jq '.pr' <<< "$snapshot" > "$out/pr.json"
jq '.threads' <<< "$snapshot" > "$out/threads.json"
jq '.issue_comments' <<< "$snapshot" > "$out/issue-comments.json"
jq '.reviews' <<< "$snapshot" > "$out/reviews.json"

{
	jq -r '"# PR \(.number): \(.title)\n\n\(.url)\nauthor: \(.author.login)\nbranch: \(.headRefName) -> \(.baseRefName)   head: \(.headRefOid[0:9])   state: \(.state)\ncommits: \(.commits | map(.oid[0:9] + " " + .messageHeadline) | join(" | "))\n"' "$out/pr.json"
	echo "## Review threads (in file order; resolved ones included)"
	echo
	jq -r '
		sort_by(.path, (.line // .originalLine // 0)) | to_entries[] |
		"=== T\(.key + 1) [\(if .value.isResolved then "resolved" else "open" end)\(if .value.isOutdated then ", outdated" else "" end)] \(.value.path):\(.value.line // .value.originalLine // "?")  \(.value.comments.nodes[0].url)\n" +
		(.value.comments.nodes | map("--- \(.author.login) @ \(.createdAt) (id \(.databaseId))\n\(.body)\n") | join("\n"))
	' "$out/threads.json"
	echo
	echo "## Reviews (review-level bodies)"
	echo
	jq -r '.[] | select(.body != "") | "=== \(.user.login) \(.state) @ \(.submitted_at) \(.html_url)\n\(.body)\n"' "$out/reviews.json"
	echo
	echo "## Conversation comments (bot summaries live here)"
	echo
	jq -r '.[] | "=== \(.user.login) @ \(.created_at) \(.html_url)\n\(.body)\n"' "$out/issue-comments.json"
} > "$out/digest.md"

# Index numbered findings, including lines that start with HTML wrappers.
# Keep the matched lines verbatim so titles and code survive.
jq -c '.[]' "$out/issue-comments.json" | while IFS= read -r comment; do
	lines=$(jq -r '.body // ""' <<< "$comment" | sed -nE '/^[[:space:]]*(<[^>]+>[[:space:]]*)*[0-9]+\\?\.[[:space:]]+[^[:space:]]/p')
	if [ -n "$lines" ]; then
		jq -r '"=== \(.user.login) \(.html_url)"' <<< "$comment"
		printf '%s\n\n' "$lines"
	fi
done > "$out/summary-findings.txt"

jq -c '.fingerprint' <<< "$snapshot" > "$out/fingerprint.json"

threads=$(jq length "$out/threads.json")
open=$(jq '[.[] | select(.isResolved | not)] | length' "$out/threads.json")
echo "wrote $out"
echo "threads: $threads ($open open)   reviews: $(jq length "$out/reviews.json")   conversation comments: $(jq length "$out/issue-comments.json")"
[ -s "$out/summary-findings.txt" ] && echo "numbered summary lines listed in summary-findings.txt (dismiss by title; numbers change on rescan)"
echo "read $out/digest.md"
