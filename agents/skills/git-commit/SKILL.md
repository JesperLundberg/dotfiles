---
name: git-commit
description: Create atomic git commits with messages that clearly explain what changed and why. Use when the user asks to commit, save changes to git, or split work into commits.
---

# Git Commit

Create atomic commits: each commit is one logical change, and its message explains what changed and why.

## Workflow

1. **Inspect the state**
   - `git status --short`
   - `git diff` (unstaged) and `git diff --staged` (staged)
   - `git log --oneline -10` to match the repo's existing message style.
2. **Plan the commits** before staging anything. Group changes by single purpose:
   - A bug fix, a feature, a refactor, a docs update, a config/dependency change, and a formatting-only change are each separate commits.
   - Refactors go in their own commit, before the feature that relies on them.
   - Tests go with the code they test, unless they are independent.
   - Each commit must leave the project in a working state (builds, tests pass).
3. **Stage only what belongs to one commit**
   - Use `git add <paths>` for whole files.
   - When a file has mixed changes, stage hunks: `git add -p <file>`. If interactive mode isn't possible, build a patch and use `git apply --cached`: save `git diff <file>` to a scratch file, keep the header plus only the wanted `@@` hunks (split with a regex on `^@@ `), then `git apply --cached <patch>`. Hunks must not overlap, otherwise the second commit's context won't match.
   - Never use `git add -A` or `git add .` unless every change belongs to the one commit.
4. **Verify what's staged**: `git diff --staged`. Confirm it contains exactly one logical change and no stray debug code, secrets, or unrelated files.
5. **Commit** with a message in the format below. Use multiple `-m` flags or a heredoc for the body.
6. **Repeat** for the remaining changes, then show `git log --oneline` for the new commits.

## Message format

```
<type>(<optional scope>): <summary>

<body: why this change was needed, and what it does at a high level>

<optional footer: Fixes #123, BREAKING CHANGE: ...>
```

### Subject line
- Imperative mood: "Add", "Fix", "Remove" (not "Added" or "Adds").
- 50 characters or fewer where possible, 72 max. No trailing period.
- Say what changed specifically. Avoid vague words such as "update", "fix stuff", "changes", "wip".
- Types: `feat`, `fix`, `refactor`, `perf`, `docs`, `test`, `build`, `ci`, `chore`, `style`.
  If the repo's history does not use Conventional Commits, follow the repo's style instead.

### Body (required unless the change is truly trivial)
- Wrap at 72 characters.
- Explain **why**: the problem, the motivation, or the constraint. The diff already shows how.
- Mention notable decisions, trade-offs, or alternatives rejected.
- Mention side effects or behaviour changes.

### Example

```
fix(auth): reject expired tokens during refresh

Refresh requests accepted tokens that were past their expiry, so a
stolen token could be renewed indefinitely. Validate the expiry claim
before issuing a new token and return 401 when it has passed.

Fixes #482
```

## Rules

- One logical change per commit. If the summary needs "and", split it.
- Do not mix formatting or whitespace changes with functional changes.
- Never commit secrets, build artifacts, or unrelated files. Warn the user if found.
- Do not amend, rebase, force-push, or push unless explicitly asked.
- Do not skip hooks (`--no-verify`). If a hook fails, fix the cause and create a new commit.
- If the working tree contains unrelated changes that split cleanly by file or topic (the user is happy with this), commit them as separate commits without asking. Show the plan and ask only when the grouping is genuinely ambiguous.
- "Commit and push" is explicit consent to push: run a plain `git push` once, after all commits, and never force.
- Run each git command separately (stage, commit, push) rather than chaining them. Exception: `git commit` followed by `git status`/`git log` to report the result is fine.
- Mixed hunks in one file: write the filtered patch to $TMPDIR with the execute_code tool (header lines + the wanted `@@` hunk, ending with a newline), then `git apply --cached` it; stage the remaining files with explicit paths.
- Before switching branches, `git stash` unrelated uncommitted edits and pop them on the original branch afterwards. Never chain `checkout` and `merge` with `&&`.
- If there is nothing to commit, say so.
- For syncing `main` into the lean `tinyConfig` branch of ~/dotfiles, use `dotfiles-tinyconfig-sync`.
