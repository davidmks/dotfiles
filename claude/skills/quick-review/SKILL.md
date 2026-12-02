---
name: quick-review
description: >-
  Plain common-sense review of the PR on the current branch. Read the diff, use
  your judgment, and do not call other skills. Use it when the user says
  "review this PR" and wants a quick pass, not a full review harness.
allowed-tools: "Bash Read Grep Glob"
---

# Quick Review

Review the PR on the current branch. Do not call any other skills. Read the
diff and think.

## Steps

1. Get the diff.
   1. Find the branch that this PR targets. Do not assume `main`. Check the
      remote default with `git symbolic-ref refs/remotes/origin/HEAD`. If the
      branch started from a different branch, use that one.
   2. Get the base with `git merge-base HEAD origin/<target>`.
   3. Run `git diff <base>...HEAD`.

2. Read `CLAUDE.md` and any files under `.claude/` that look like project rules.

3. Read more than the diff. The diff shows what changed, not whether the change
   is right. The branch is checked out, so use the whole tree:
   - Open the full files, and read the functions that contain the changes.
   - Follow the callers of every changed function.
   - Check whether new code repeats a pattern that already exists elsewhere.

## What to check

- **Project rules.** Does the PR follow `CLAUDE.md` and the rules files? Name
  each place where it does not.
- **Patterns.** Does it match how the rest of the codebase does things? If it
  adds a new way to do something that already has a pattern, say so.
- **Simpler?** If code could be shorter or clearer, or could reuse existing
  code, suggest it.
- **Would you do it differently?** If yes, say what and why.
- **Wrong or dangerous.** Flag bugs, code that makes mistakes easy, security
  issues and anything that could break.

## Output

This skill is read-only. Do not edit, commit or push. Only report what you
found.

Group the findings by the sections above. Leave out a section if you have
nothing for it. Put wrong or dangerous findings first. Be specific: name the
file and the line.
