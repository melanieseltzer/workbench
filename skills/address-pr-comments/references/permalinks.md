# Check one feedback permalink

Use the PR metadata returned by the `--pr-only` command in the skill
instructions. Take `host`, `owner`, `repo`, and `pr` from the returned PR URL.
Take `id` from the original permalink's fragment. Fetch the item with
`gh api --hostname "$host" "$endpoint"` using the linked base repository.

| Fragment | Endpoint |
| --- | --- |
| `#discussion_r<ID>` | `repos/$owner/$repo/pulls/comments/$id` |
| `#issuecomment-<ID>` | `repos/$owner/$repo/issues/comments/$id` |
| `#pullrequestreview-<ID>` | `repos/$owner/$repo/pulls/$pr/reviews/$id` |

Confirm the returned ID and PR match the permalink. Use `pull_request_url`
for reviews and inline comments, and `issue_url` for conversation comments.
Skip pending reviews. For an inline comment, use the REST response's `node_id`
to check its GraphQL `state` and `outdated` fields. Assess submitted comments.
Use a review's `commit_id` to locate the reviewed commit. For an outdated
inline comment, use its `original_commit_id` and `diff_hunk` to establish the
claim, then check the current head.

Read the linked body and any evidence needed for its verdict. For live thread
status or replies, fetch the thread by its saved GraphQL ID when available
and confirm it contains the linked comment. Otherwise, when you need a
snapshot to find the thread, select only the entry in `threads.json` whose
comments include a `databaseId` that matches the permalink. A link may point
to a reply. Keep the assessment focused on the linked item.
