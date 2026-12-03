---
name: ticket-branch-rename
disable-model-invocation: true
argument-hint: "[TICKET-KEY]"
description: Rename the current branch to the fotingo format <type>/<key>_<summary> using the Jira ticket. Never pushes.
allowed-tools: Bash(git branch:*), Bash(git rev-parse:*), Bash(fotingo inspect:*)
---

# Ticket Branch Rename

Rename the current branch using the Jira ticket's key, type and title:

```
<type>/<key>_<summary>
```

- `<type>`: `b` for Bug, `c` for Task, `s` for Spike, `d` for Tech Debt, `f` for anything else.
- `<key>`: the ticket key in lowercase, e.g. `proj-123`.
- `<summary>`: the ticket title in lowercase, words separated by single underscores, only `a`–`z`,
  `0`–`9` and `_`, at most 72 characters, no trailing underscore.

Example: Bug PROJ-123 "[Auth] Fix login redirect (SSO)" →
`b/proj-123_auth_fix_login_redirect_sso`

Use the ticket key from `$ARGUMENTS` or the current branch name, and the ticket details already in
the conversation. If the type or title is missing, run `fotingo inspect -i <KEY>` and use
`.issue.type` and `.issue.summary`.

If `git rev-parse --abbrev-ref @{u}` succeeds, the branch has been pushed: stop and tell the user
instead of renaming. Otherwise run `git branch -m <new-name>` and report `<old> → <new>`.
