---
description: Auto-stage relevant changes and create a conventional commit
argument-hint: [optional paths or a hint about what to commit]
---

Stage the relevant changes yourself and generate a conventional commit message.
Never ask me to run `git add`.

User input (optional): $ARGUMENTS

## Steps

1. Run `git status --porcelain --untracked-files=all` to see staged, unstaged
   and untracked files. If there are no changes, say so and stop.
2. Choose what to commit:
   - If I gave paths or a hint above, commit only the changes that match it.
   - Else if something is already staged, treat that as my selection. Commit
     only that, and list what you left out.
   - Else consider all unstaged and untracked files.
3. Read the changes before staging: `git diff --cached` for staged files,
   `git diff` for unstaged files, and Read for untracked files.
4. Group the changes by logical purpose. If there is more than one group, propose
   one commit per group and handle them one at a time.
5. Stage the files for the current commit with `git add -- <path> ...`, naming
   each path. Never use `git add -A`, `git add .` or `git add -f`.
6. Run `git diff --cached --stat` and `git diff --cached` to verify that the
   staged content is exactly what you intend to commit.
7. Determine the commit type:
   - `feat`: Add, change or remove a feature in the API, UI or IaC
      (including backups, monitoring and recovery)
   - `fix`: Fix a bug in the API, UI or IaC
   - `refactor`: Restructure code without changing behavior
   - `perf`: A refactor that specifically improves performance
   - `style`: Formatting only (whitespace, semicolons); no behavior change
   - `test`: Add or correct tests
   - `docs`: Change documentation only
   - `build`: Change build tools, dependencies, project version,
      CI/CD pipelines or deployment scripts
   - `revert`: Undo an earlier commit
   - `chore`: Other maintenance (`.gitignore`, bump version from base OS docker image,...)
8. Identify the scope from the most affected module/directory.
9. Write the message, then show me the staged files, any skipped files (with the
   reason) and the message. Wait for my approval before running `git commit`.

## Never stage automatically

- Secrets: `.env*`, private keys, certificates, credentials, or any file whose
  content contains a token or password
- Generated files and build artifacts: `dist/`, `build/`, `node_modules/`,
  coverage output, logs, caches
- Lock files, unless the matching dependency manifest is in the same commit
- Large or unexpected binary files
- Temporary, debug or personal editor files
- Files with merge conflicts

If unsure about a file, leave it out and tell me.

## Format

```
type(scope): subject line in imperative mood

Optional body explaining motivation and context.
Any breaking changes noted with BREAKING CHANGE: prefix.
```

## Rules

- Subject line: imperative mood, no period, max 72 characters.
- Body: add one for non-trivial changes, explaining **why** rather than what.
  Wrap at 80 characters, with a blank line after the subject.
- If I reject the commit, unstage only the files you staged, using
  `git restore --staged -- <path> ...`. Leave my own staged files alone.
- Never discard or modify working tree changes. Never push.
