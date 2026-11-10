#!/usr/bin/env bash
# Fetch every piece of feedback on a pull request into one directory.
#
# Usage: fetch-pr-feedback.sh <pr-number> [--repo owner/name] [--out dir]
#        fetch-pr-feedback.sh <pr-number> [--repo owner/name] --check
#
# --check prints a one-line fingerprint and writes nothing: head commit, state,
# thread and comment counts, and the newest create or edit time. It changes when
# anything on the PR changes, so a later run can compare it before a full fetch.
#
# Writes:
#   pr.json             title, author, branch, head commit, body, url, commits
#   threads.json        every review thread (resolved ones too), with each comment's url
#   issue-comments.json conversation-tab comments (bot summaries live here)
#   reviews.json        review-level bodies (Copilot's overview, Qodo's header)
#   digest.md           all of the above as text, HTML stripped, one block per thread
#   summary-findings.txt numbered findings inside summary comments, with their current number
#   fingerprint.json    the --check fingerprint at fetch time
#
# Needs gh (authenticated) and jq.
set -euo pipefail

pr=""
repo=""
out=""
check=false
while [ $# -gt 0 ]; do
	case "$1" in
		--repo) repo="$2"; shift 2 ;;
		--out) out="$2"; shift 2 ;;
		--check) check=true; shift ;;
		-h|--help) sed -n '2,21p' "$0"; exit 0 ;;
		*) pr="$1"; shift ;;
	esac
done
[ -n "$pr" ] || { echo "usage: $0 <pr-number> [--repo owner/name] [--out dir]" >&2; exit 2; }
pr="${pr##*/pull/}"; pr="${pr%%#*}"
[ -n "$repo" ] || repo="$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null)" || { echo "not inside a git checkout: pass --repo owner/name" >&2; exit 2; }
owner="${repo%%/*}"; name="${repo##*/}"

fingerprint() {
	gh api graphql -f query='
query($owner: String!, $name: String!, $pr: Int!) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $pr) {
      state headRefOid
      reviewThreads(first: 100) {
        totalCount
        nodes { isResolved comments(first: 50) { nodes { updatedAt } } }
      }
      comments(last: 100) { totalCount nodes { updatedAt } }
      reviews(last: 100) { totalCount nodes { updatedAt } }
    }
  }
}' -F owner="$owner" -F name="$name" -F pr="$pr" | jq -c '.data.repository.pullRequest | {
		head: .headRefOid,
		state,
		threads: .reviewThreads.totalCount,
		open: [.reviewThreads.nodes[] | select(.isResolved | not)] | length,
		comments: .comments.totalCount,
		reviews: .reviews.totalCount,
		latest: [.reviewThreads.nodes[].comments.nodes[].updatedAt, .comments.nodes[].updatedAt, .reviews.nodes[].updatedAt] | max
	}'
}

if $check; then fingerprint; exit 0; fi

[ -n "$out" ] || out="./pr-${pr}-feedback"
mkdir -p "$out"

gh pr view "$pr" --repo "$repo" --json number,title,author,headRefName,headRefOid,baseRefName,url,body,state,commits > "$out/pr.json"

gh api graphql --paginate -f query='
query($owner: String!, $name: String!, $pr: Int!, $cursor: String) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $pr) {
      reviewThreads(first: 100, after: $cursor) {
        pageInfo { hasNextPage endCursor }
        nodes {
          id isResolved isOutdated path line originalLine
          comments(first: 50) {
            nodes { databaseId url author { login } body createdAt }
          }
        }
      }
    }
  }
}' -F owner="$owner" -F name="$name" -F pr="$pr" \
	| jq -s '[.[].data.repository.pullRequest.reviewThreads.nodes[]]' > "$out/threads.json"

gh api --paginate "repos/$repo/issues/$pr/comments" | jq -s 'add // []' > "$out/issue-comments.json"
gh api --paginate "repos/$repo/pulls/$pr/reviews" | jq -s 'add // []' > "$out/reviews.json"

strip_html() { sed -e 's/<img[^>]*>//g' -e 's/<[^>]*>//g' -e 's/&quot;/"/g' -e 's/&#39;/'"'"'/g' -e 's/&amp;/\&/g' -e 's/&gt;/>/g' -e 's/&lt;/</g' | cat -s; }

{
	jq -r '"# PR \(.number): \(.title)\n\n\(.url)\nauthor: \(.author.login)\nbranch: \(.headRefName) -> \(.baseRefName)   head: \(.headRefOid[0:9])   state: \(.state)\ncommits: \(.commits | map(.oid[0:9] + " " + .messageHeadline) | join(" | "))\n"' "$out/pr.json"
	echo "## Review threads (in file order; resolved ones included)"
	echo
	jq -r '
		sort_by(.path, (.line // .originalLine // 0)) | to_entries[] |
		"=== T\(.key + 1) [\(if .value.isResolved then "resolved" else "open" end)\(if .value.isOutdated then ", outdated" else "" end)] \(.value.path):\(.value.line // .value.originalLine // "?")  \(.value.comments.nodes[0].url)\n" +
		(.value.comments.nodes | map("--- \(.author.login) @ \(.createdAt) (id \(.databaseId))\n\(.body)\n") | join("\n"))
	' "$out/threads.json" | strip_html
	echo
	echo "## Reviews (review-level bodies)"
	echo
	jq -r '.[] | select(.body != "") | "=== \(.user.login) \(.state) @ \(.submitted_at) \(.html_url)\n\(.body)\n"' "$out/reviews.json" | strip_html
	echo
	echo "## Conversation comments (bot summaries live here)"
	echo
	jq -r '.[] | "=== \(.user.login) @ \(.created_at) \(.html_url)\n\(.body)\n"' "$out/issue-comments.json" | strip_html
} > "$out/digest.md"

# Numbered findings inside summary comments. Bots renumber these on every rescan,
# so the title is the stable key, not the number.
: > "$out/summary-findings.txt"
count=$(jq length "$out/issue-comments.json")
i=0
while [ "$i" -lt "$count" ]; do
	lines=$(jq -r ".[$i].body" "$out/issue-comments.json" | strip_html | grep -E '^\s*[0-9]+\\?\.\s+\S' | sed -E 's/^\s+//; s/\\\././' || true)
	if [ -n "$lines" ]; then
		jq -r ".[$i] | \"=== \\(.user.login) \\(.html_url)\"" "$out/issue-comments.json" >> "$out/summary-findings.txt"
		printf '%s\n\n' "$lines" >> "$out/summary-findings.txt"
	fi
	i=$((i + 1))
done

fingerprint > "$out/fingerprint.json"

threads=$(jq length "$out/threads.json")
open=$(jq '[.[] | select(.isResolved | not)] | length' "$out/threads.json")
echo "wrote $out"
echo "threads: $threads ($open open)   reviews: $(jq length "$out/reviews.json")   conversation comments: $(jq length "$out/issue-comments.json")"
[ -s "$out/summary-findings.txt" ] && echo "summary-only findings listed in summary-findings.txt (dismiss by title; numbers change on rescan)"
echo "read $out/digest.md"
