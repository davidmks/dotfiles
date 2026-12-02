---
name: pr-comments
description: >-
  Read the review comments that bots and colleagues left on a PR, judge each
  claim against the code, and report what is worth acting on before changing
  anything. Use it to react to what others said. For a fresh opinion on the
  diff, use quick-review.
disable-model-invocation: true
argument-hint: "[pr-number]"
allowed-tools: "Bash Read Grep Glob Edit Write"
---

# PR Comments

Someone else reviewed this PR. Find out what they said, decide which parts are
right, and report before you change anything.

## 1. Fetch

Use the PR of the current branch (`gh pr view --json number`), or the number
the user gave you. Comments are in three places, and `gh pr view --comments`
shows only one of them. So fetch all three in one call. `gh` fills in `{owner}`
and `{repo}` from the current repo:

```bash
gh api graphql -F owner='{owner}' -F repo='{repo}' -F num=NUM -f query='
query($owner:String!,$repo:String!,$num:Int!){
  repository(owner:$owner,name:$repo){
    pullRequest(number:$num){
      comments(first:50){nodes{author{login} body}}
      reviews(first:50){nodes{author{login} state body}}
      reviewThreads(first:100){nodes{
        isResolved isOutdated path line
        comments(first:20){nodes{author{login} body}}
      }}
    }
  }
}' --jq '.data.repository.pullRequest | {
  threads: [.reviewThreads.nodes[] | select(.isResolved | not)],
  reviews: [.reviews.nodes[] | select(.body != "")],
  comments: .comments.nodes
}'
```

The `--jq` filter removes resolved threads before they reach your context. On a
PR with a long, settled history, they are most of the output. Bot comments are
long, so expect this call to use many tokens on a busy PR.

Then clean up the list:

- Remove the user's own comments, unless one reads like a note to self.
- Merge duplicates. Two bots on the same line are one finding.
- `isOutdated` means the code changed under the comment. Check whether the
  comment still applies. Do not remove it only because it is outdated.

If no comments are left, say so and stop.

## 2. Judge each one against the code

Open the file that each comment points at. Read enough of the code around it to
decide for yourself. If the claim is about behavior, follow the callers. If it
is about project conventions, read `CLAUDE.md` and the files under `.claude/`.

Review bots match patterns. They flag code that looks wrong alone but is
correct in context. Examples: a check that seems missing but happens earlier, a
bug in a branch that the data cannot reach, or a convention complaint that does
not match how this repo does it. Confident wording is not evidence. If you pass
the list on without checking it, you save the user no work. You also add the
risk that someone applies a wrong suggestion.

Give each comment one of three verdicts:

- **Valid**: the claim is true and the fix is clear.
- **Invalid**: the claim is false. Name the specific code that proves it false.
  "The bot missed something" is not a reason.
- **Needs the user's call**: the claim is true, but the fix is a question of
  scope, taste or tradeoff, or it belongs in a separate PR.

If you are unsure, choose the third verdict. Do not guess. A wrong "valid" does
more harm than an honest "unsure".

## 3. Report, then stop

Group the findings by verdict, with valid first. For each finding, give the
source, the file and line, the claim in one line and the fix in one line.

Then stop. Do not edit, commit or push. The user runs this skill to decide what
to do, so a report that comes after the edits is useless to them. This rule
applies even when every finding looks obviously correct, and even in a session
that approves tool calls automatically. The stop is the purpose of the skill.

Never reply to a comment, resolve a thread, approve, request changes or merge.
Those actions go out under the user's name.

## 4. Apply what the user picks

Change only what the user named. If they leave out a finding that you called
valid, leave it alone too. If a fix shows a related problem, tell the user.
Do not widen the change without asking.
