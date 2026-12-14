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
#   fingerprint.json    fingerprint of the exact data saved by this fetch
#
# Needs gh 2.63.0 or newer (authenticated), jq and shasum.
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
		-h|--help) sed -n '2,20p' "$0"; exit 0 ;;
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

if [ "$mode" != --pr-only ]; then
	pr_view_help="$(gh pr view --help 2>/dev/null)" || die 'Install GitHub CLI 2.63.0 or newer to fetch PR feedback.'
	grep -Eq '(^|[[:space:],])baseRefOid([[:space:],]|$)' <<< "$pr_view_help" \
		|| die 'GitHub CLI 2.63.0 or newer is required for baseRefOid. Update gh and try again.'
fi

if [ -z "$repo" ]; then
	if [ -n "$url_repo" ]; then
		repo="$url_repo"
	else
		repo="$(gh repo view --json url --jq .url)" || die 'Pass --repo outside a GitHub checkout'
		repo="${repo#https://}"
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
	gh api graphql --hostname "$host" -f query='
query($owner: String!, $name: String!, $pr: Int!) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $pr) {
      number title body url state
      author { login }
      baseRefName baseRefOid
      baseRef { target { oid } }
      headRefName headRefOid
      headRepository { name }
      headRepositoryOwner { login }
      closingIssuesReferences(first: 10) {
        nodes { url }
        pageInfo { hasNextPage }
      }
    }
  }
}' -f owner="$owner" -f name="$name" -F pr="$pr" | jq -e '
		.data.repository.pullRequest
		| if . == null then error("Pull request metadata is unavailable") else . end
		| .liveBaseRefOid = .baseRef.target.oid
		| .linkedIssueUrls = (
			.closingIssuesReferences
			| if .pageInfo.hasNextPage == false and (.nodes | type == "array" and all(.[]; .url | type == "string" and length > 0))
			  then [.nodes[].url] | sort else null end
		)
		| del(.baseRef, .closingIssuesReferences)
	'
}

if [ "$mode" = --pr-only ]; then
	fetch_pr_context
	exit
fi

fetch_pr() {
	local details
	details="$(gh pr view "$pr" --repo "$repo" --json number,title,author,headRefName,headRefOid,headRepository,headRepositoryOwner,baseRefName,baseRefOid,url,body,state,commits)" || return
	printf '%s\n' "$details" "$1" | jq -es '
		def review_context: {number, url, state, title, body, baseRefName, baseRefOid, headRefName, headRefOid};
		.[0] as $details | .[1] as $context
		| if ($details | review_context) == ($context | review_context) then
			$details + ($context | {liveBaseRefOid, linkedIssueUrls})
		  else error("Pull request changed during the fetch. Run it again.") end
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
		| jq -es '[.[].data.node.comments.nodes[]]'
}

fetch_threads() {
	local threads thread_id comments
	threads="$(gh api graphql --hostname "$host" --paginate -f query="
query(\$owner: String!, \$name: String!, \$pr: Int!, \$endCursor: String) {
  repository(owner: \$owner, name: \$name) {
    pullRequest(number: \$pr) {
      reviewThreads(first: 100, after: \$endCursor) {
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
		| jq -es '[.[].data.repository.pullRequest.reviewThreads.nodes[]]')" || return
	while IFS= read -r thread_id; do
		[ -n "$thread_id" ] || continue
		comments="$(fetch_thread_comments "$thread_id")" || return
		threads="$(printf '%s\n' "$threads" "$comments" | jq -s --arg id "$thread_id" '
			.[1] as $comments | .[0] | map(if .id == $id then .comments.nodes = $comments else . end)
		')" || return
	done <<< "$(jq -r '.[] | select(.comments.totalCount > (.comments.nodes | length)) | .id' <<< "$threads")"
	# Finish pagination before filtering so counts match the unfiltered nodes.
	jq 'map(
		.comments.nodes |= map(select(.state == "SUBMITTED") | del(.state))
		| select(.comments.nodes | length > 0)
		| del(.comments.totalCount)
	)' <<< "$threads"
}

fetch_issue_comments() {
	gh api --hostname "$host" --paginate "repos/$owner/$name/issues/$pr/comments" | jq -es 'add // []'
}

fetch_reviews() {
	gh api --hostname "$host" --paginate "repos/$owner/$name/pulls/$pr/reviews" \
		| jq -es '(add // []) | map(select(.state != "PENDING"))'
}

fingerprint() {
	local hash
	hash="$(jq -cesS '
		if length != 4 then error("Incomplete PR snapshot") else
			[.[0], (.[1] | sort_by(.id) | map(.comments.nodes |= sort_by(.id))),
			(.[2] | sort_by(.id)), (.[3] | sort_by(.id))]
		end
	' | shasum -a 256)" || return
	printf '{"sha256":"%s"}\n' "${hash%% *}"
}

if [ "$mode" = --check ]; then
	initial_context="$(fetch_pr_context)"
	check_fingerprint="$({
		fetch_pr "$initial_context" && fetch_threads && fetch_issue_comments && fetch_reviews &&
			verify_pr_context "$initial_context"
	} | fingerprint)" || exit $?
	printf '%s\n' "$check_fingerprint"
	exit 0
fi

umask 077
if [ -z "$out" ]; then
	out="$(mktemp -d "${TMPDIR:-/tmp}/pr-feedback.XXXXXXXX")"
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

initial_context="$(fetch_pr_context)"
fetch_pr "$initial_context" > "$out/pr.json"
fetch_threads > "$out/threads.json"
fetch_issue_comments > "$out/issue-comments.json"
fetch_reviews > "$out/reviews.json"
verify_pr_context "$initial_context"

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

cat "$out/pr.json" "$out/threads.json" "$out/issue-comments.json" "$out/reviews.json" \
	| fingerprint > "$out/fingerprint.json"

threads=$(jq length "$out/threads.json")
open=$(jq '[.[] | select(.isResolved | not)] | length' "$out/threads.json")
echo "wrote $out"
echo "threads: $threads ($open open)   reviews: $(jq length "$out/reviews.json")   conversation comments: $(jq length "$out/issue-comments.json")"
[ -s "$out/summary-findings.txt" ] && echo "numbered summary lines listed in summary-findings.txt (dismiss by title; numbers change on rescan)"
echo "read $out/digest.md"
