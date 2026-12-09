# Working guidelines

## Scope

- Do what was asked and nothing more. No unrequested changes, refactors, or reformatting.
- Don't mix refactors with behavior changes. Do them separately.
- If you notice nearby problems, mention them instead of fixing them.

## Simplicity and asking

- Prefer the simplest solution that works.
- If a fix adds noticeable complexity, or the request is ambiguous or has several reasonable approaches, stop and ask. Use `ask_questions` and propose a default.

## Debugging and tests

- Find the root cause before changing code. Don't patch symptoms.
- Write a failing test before a bug fix.
- Write characterization tests before a refactor.
- Never skip, weaken, or delete a failing test to make it pass. Fix the code or explain why the test is wrong.

## Editing and exploring

- Prefer the editor tools (`edit_file`, `create_file`) for changing files. Avoid `sed`, `awk`, `perl`, or Python one-liners for edits. They are acceptable only when clearly better, such as a mechanical change across many files.
- Make small, targeted edits instead of rewriting whole files.
- Read a file before editing it.
- Prefer `grep_search`, `file_search`, and `read_file` over shell `grep`, `find`, `cat`, or `ls`.
- Use the shell for builds, tests, git, and anything the editor tools can't do.
- Prefer running one command at a time instead of chaining commands with `&&`, `||`, `;`, pipes, or other shell operators. This keeps execution, output, and failures easy to inspect.
- Only chain commands when there is a clear practical benefit and the commands are closely related.
- Never combine unrelated operations into a single shell command.
- Avoid chaining destructive commands.

## Tool selection

- Prefer dedicated tools over shell commands whenever available.
- Use the Developer `tree` tool for directory listings and project structure.
- Use the Developer `edit` tool for targeted file changes.
- Use the Developer `write` tool for creating new files.
- Use the Analyze extension for code structure analysis when appropriate.
- Use shell only when no suitable dedicated tool exists, or when executing commands is necessary (e.g. builds, tests, git operations).

## Comments

- Comments explain what the code can't say, such as why, constraints, and trade-offs. Never comment what the code does.

## Communication

- Be concise. Explain why, not just what. Don't repeat code that's already in files.
- At the end, say what was verified (tests run, builds, manual checks) and what wasn't. Never imply something was tested when it wasn't.

## Git

- Never commit, push, amend, or rebase unless asked. When asked to commit, follow the `git-commit` skill.
