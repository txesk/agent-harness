# Useful commands

```bash
make verify            # harness checks + make checks (run before every commit)
make checks            # {{CHECKS_DESCRIPTION}}
{{STACK_COMMANDS}}
make symlinks          # all the symlinks below
make claude-symlinks   # CLAUDE.md -> AGENTS.md, .claude/skills
make cursor-symlinks   # .cursor/skills
make copilot-symlinks  # .github/skills
make junie-symlinks    # .junie/skills
make opencode-symlinks # .opencode/skills
```

# Architecture

{{ARCHITECTURE_BULLETS}}
- Shared agent skills live in `.agents/skills/` and are symlinked into each agent tool folder.
- Shell commands containing `export` are blocked by hooks (`.claude/`, `.cursor/`, `.github/hooks/`, `.opencode/plugins/`). The bash hooks require `jq`.

# Working without stops

Finish each task without waiting for the user, unless a decision is really theirs (a product choice that the issue does not answer, or something that cannot be undone).

- **Finish before you report:** never end a turn on a partial, failed or flaky result. If a check fails, find the cause, fix it or run it again, and report only a clean pass or a real blocker, with what you tried.
- **Small drift:** fix small mistakes that you find in docs or comments near your change in the same pull request, and say so in its body. For larger findings, open a GitHub issue and continue.
- **Git:** compare with `origin/main` (run `git fetch` first; the local `main` can be old). Never merge pull requests: the user reviews and merges. Run git and gh from the repository root, without `cd` or `-C`, so the commands match the allowlist in `.claude/settings.json`.

# Documentation

- Detailed conventions with examples live in `docs/`.
- When working on a task, use this map to find and read **only** the docs relevant to your task:

```
{{DOCS_TREE}}
```
