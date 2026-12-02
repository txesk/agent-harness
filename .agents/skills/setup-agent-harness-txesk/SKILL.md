---
name: setup-agent-harness-txesk
description: Bootstrap a minimal agent harness (AGENTS.md, CLAUDE.md symlink, docs map, shared skills folder symlinked for Claude Code, Cursor, Copilot, Junie and OpenCode, export-blocking hooks, Claude permissions and a `make verify` target) in the current project. Use when the user asks to set up, add or initialize an agent harness in a new or existing project.
disable-model-invocation: false
user-invocable: true
metadata:
  author: txesk
  version: "1.0"
  license: MIT
---

# 🧰 Set up a minimal agent harness

This skill reproduces the harness from [txesk/homeFinanceTracker#1](https://github.com/txesk/homeFinanceTracker/issues/1) (adapted from [txesk/agent-harness](https://github.com/txesk/agent-harness)) in any project. Everything it needs is bundled in this folder:

- `templates/`: files copied into the project as they are (paths mirror the project root; `gitignore` becomes `.gitignore`).
- `references/AGENTS.template.md`: the `AGENTS.md` skeleton with `{{PLACEHOLDERS}}` you fill in.
- `scripts/install.sh <project>`: copies `templates/` without overwriting anything; appends missing lines to an existing `.gitignore`.
- `scripts/check-hooks.sh <project>`: checks every bash hook blocks `export FOO=bar` and allows `echo report`.

`<skill>` below means this skill's folder.

## 1. Look at the project

Run from the project root (the git repository root; if there is no git repository, ask before running `git init`).

- List what exists: `AGENTS.md`, `CLAUDE.md`, `Makefile`, `.gitignore`, `.claude/`, `.cursor/`, `.github/`, `.junie/`, `.opencode/`, `.agents/skills/`, `docs/`.
- Detect the stack from its manifests (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `Gemfile`, `composer.json`, …) and find its lint, typecheck, test, build and dev commands.
- If the project is empty, the stack is "not chosen yet". Do not invent one.
- Check `jq` is installed (`command -v jq`): the hooks and `verify.sh` need it. If it is missing, say so in the final report.

Ask the user only if something is truly theirs to decide (for example, an existing `AGENTS.md` or `Makefile` whose content would change a lot). Otherwise go on with sensible defaults.

## 2. Copy the templates

```bash
bash <skill>/scripts/install.sh .
```

For every `SKIPPED (exists)` file, merge the harness part into the existing file by hand:

- `Makefile`: add the targets and `.PHONY` entries that are missing; keep the existing targets.
- `.claude/settings.json`: merge the `permissions.allow`, `permissions.deny` and `hooks.PreToolUse` entries; keep the user's own entries.
- `.cursor/hooks.json`, `.github/hooks/hooks.json`: add the hook entry to the existing array.
- `AGENTS.md`: see step 3.

## 3. Adapt to the stack

**`Makefile` `checks` target.** Replace the placeholder with the stack's real lint + typecheck + test commands, each on its own `@` line (for example `@npm run lint`, `@npm run typecheck`, `@npm test`). Leave the placeholder only when the stack is not chosen yet.

**`.claude/settings.json` allowlist.** Add the exact stack commands the agent runs often (for example `Bash(npm test)`, `Bash(npm test -- *)`, `Bash(npm run lint)`, `Bash(npm run build)`). Keep the `deny` list: no merging pull requests, no pushing to `main`, no force-pushes.

**`AGENTS.md`.** Write it from `references/AGENTS.template.md`:

- `{{CHECKS_DESCRIPTION}}`: what `make checks` runs (for example `lint + typecheck + test`), or `application checks (none until the stack is chosen)`.
- `{{STACK_COMMANDS}}`: one line per useful stack command with a short comment (dev server, build, lint fix, single test). If the stack is not chosen, write `# application commands will be added once the stack is chosen`.
- `{{ARCHITECTURE_BULLETS}}`: short bullets with the stack, storage, i18n and the main source/test paths. If the stack is not chosen, say so in one bullet.
- `{{DOCS_TREE}}`: the tree of every file under `docs/`, drawn with `├──`, `└──` and `│` exactly as `scripts/verify.sh` parses it (folders end with `/`). Generate it from the real files, never by hand from memory.

If `AGENTS.md` already exists, keep its content and add only the missing sections (`Useful commands`, `Architecture`, `Working without stops`, `Documentation`). Never delete content the user wrote.

**`docs/`.** The skill always adds `docs/documentation-guidelines.md`: every convention doc follows its template. If the project's stack matches the conventions in [txesk/agent-harness/docs](https://github.com/txesk/agent-harness/tree/main/docs) (Next.js, hexagonal architecture/DDD, DIOD, Postgres, Jest, skills), copy only the docs that apply, for example:

```bash
gh api repos/txesk/agent-harness/contents/docs/testing/object-mothers.md --jq .content | base64 -d > docs/testing/object-mothers.md
```

List the folder first with `gh api repos/txesk/agent-harness/contents/docs`. Do not copy docs for tools the project does not use.

## 4. Generate the symlinks

```bash
make symlinks
```

This creates `CLAUDE.md -> AGENTS.md` next to every `AGENTS.md`, and `.claude/skills`, `.cursor/skills`, `.github/skills`, `.junie/skills`, `.opencode/skills` -> `../.agents/skills`. Keep them in git. If a real `CLAUDE.md` file (not a symlink) already exists, the script skips it: merge its content into `AGENTS.md` and ask the user before replacing it with the symlink.

## 5. Verify

```bash
bash <skill>/scripts/check-hooks.sh .
make verify
```

Both must pass. If one fails, find the cause, fix it and run both again. Report only a clean pass or a real blocker.

## 6. Report

Show the user:

- The files created, the files merged by hand and anything skipped.
- What still depends on them (for example: the stack is not chosen, `jq` or `shellcheck` is missing).
- A suggested commit message, such as `feat: add minimal agent harness with docs, symlink scripts and export hooks`.

Do not commit, push or open a pull request unless the user asks.
