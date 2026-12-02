---
name: start-ticket
description: Read a Notion ticket and explain it in plain language. Use when the user runs /start-ticket with a ticket URL or ID, or asks what a ticket is about. It only explains. It does not plan or write code.
disable-model-invocation: true
argument-hint: "<notion-url-or-ticket-id>"
allowed-tools: "mcp__claude_ai_Notion__notion-fetch mcp__claude_ai_Notion__notion-search mcp__claude_ai_Notion__notion-get-comments"
disallowed-tools: "Edit Write NotebookEdit"
---

# Read a ticket

**Input**: `$ARGUMENTS` is a Notion ticket URL or ID (for example `GEN-14742`).

## Steps

### 1. Fetch the ticket

Fetch it with `mcp__claude_ai_Notion__notion-fetch`, and pass `include_discussions: true`. If
`$ARGUMENTS` is an ID and not a URL, first find the page with `mcp__claude_ai_Notion__notion-search`.

Use these tool names. Do not use `mcp__notionMCP__*`. That server is not set up on this machine,
although several team skills still mention it.

### 2. Read the comments

If the fetch shows discussions, read them with `mcp__claude_ai_Notion__notion-get-comments`. Pass
`include_all_blocks: true` and `include_resolved: true`. Comments often contain a decision that
contradicts the ticket body, so treat them as newer than the description.

### 3. Explain it

Write a short bullet list in plain language. Say what the ticket asks for, why it is wanted and what
it affects. Explain each domain term that the ticket does not explain. Where the ticket is vague, says
nothing, or contradicts its own comments, say so. Do not smooth it over.

Stop there. End the turn and wait. Do not search the codebase, make a plan or change any file.
