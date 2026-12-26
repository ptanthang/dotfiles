---
name: git-commit
description: Create a Git commit using the Conventional Commits format after inspecting the working tree. Does NOT push. Use when the user asks to commit, stage, prepare a commit message, or follow a git commit convention (without pushing).
---

# git-commit

Create a single well-formed Git commit following the [Conventional Commits](https://www.conventionalcommits.org/) spec. Do not push.

## Steps

1. Run these in parallel:
   - `git status` (no `-uall` flag)
   - `git diff` (staged + unstaged)
   - `git log -n 10 --oneline` (match repo's commit style)
   - Pre-commit hook check (respects `core.hooksPath`, so covers husky and the pre-commit framework once installed):

     ```bash
     hook="$(git rev-parse --git-path hooks)/pre-commit"; [ -x "$hook" ] && echo "pre-commit hook: $hook"; for f in .pre-commit-config.yaml .husky/pre-commit lefthook.yml .lefthook.yml; do [ -e "$f" ] && echo "hook config: $f"; done; true
     ```

     Any output line means the repo is hooked. The trailing `true` keeps the exit code 0 when nothing is found. Run each step-1 command as its own call; don't chain them with `&&`.

   **If a pre-commit hook is configured: suggest-only mode.** Do steps 2-3 analysis but do NOT run `git add` or `git commit`. Instead print the exact `git add <paths>` and `git commit` (HEREDOC, step 4 format) commands for the user to run themselves, each in its own `bash` code block, then stop.

2. Analyze changes and pick:
   - **type**: `feat` | `fix` | `docs` | `style` | `refactor` | `perf` | `test` | `build` | `ci` | `chore` | `revert`
   - **scope** (optional): component or area in parentheses, e.g. `feat(auth):`
   - **subject**: imperative mood, lowercase, no trailing period, <=72 chars
   - **body** (optional): explain *why*, not *what*. Wrap at 72.
   - **footer** (optional): `BREAKING CHANGE:` note, or issue refs like `Closes #123`

3. Safety checks before staging:
   - Skip files that may contain secrets (`.env`, `credentials.json`, `*.pem`, `.claude/settings.local.json`). Warn the user if they explicitly ask to commit them.
   - Prefer `git add <explicit paths>` over `git add -A` / `git add .`.
   - After staging, re-run `git status` and visually confirm nothing unexpected slipped in.

4. Commit using HEREDOC for clean formatting:

   ```bash
   git commit -m "$(cat <<'EOF'
   <type>(<scope>): <subject>

   <body>

   <footer>
   <attribution>
   EOF
   )"
   ```

   `<attribution>`: use the commit attribution line Claude Code provides in its system context (e.g. `Co-Authored-By: Claude <Model> <noreply@anthropic.com>`), verbatim. If none is provided, write `Co-Authored-By: Claude <your current model name> <noreply@anthropic.com>`. Never hardcode a model name.

5. Run `git status` after commit to verify success.

6. **Do not push.** If the commit succeeds, print only the short SHA + subject line. Never mention the hook check when no hook was found.

## Rules

- NEVER amend an existing commit unless the user explicitly asks (`--amend`).
- NEVER use `--no-verify` or skip hooks unless the user explicitly asks.
- If a pre-commit hook is configured, never stage or commit yourself - suggest the commands (see step 1).
- If a hook fails on a commit you ran (e.g. commit-msg hook): fix the underlying issue, re-stage, create a NEW commit (do not amend - the failed commit never happened).
- NEVER update `git config`.
- If there are no changes, say so and exit - do not create an empty commit.

## Examples

- `feat(parser): add support for YAML frontmatter`
- `fix(auth): handle expired refresh tokens`
- `docs: add PDCA note-taking guide`
- `refactor(api)!: rename /users endpoint to /accounts` (the `!` marks a breaking change)
