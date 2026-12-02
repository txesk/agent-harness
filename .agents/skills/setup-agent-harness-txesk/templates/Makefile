.PHONY: claude-symlinks cursor-symlinks copilot-symlinks junie-symlinks opencode-symlinks symlinks verify checks

claude-symlinks:
	@bash scripts/generate-claude-symlinks.sh

cursor-symlinks:
	@bash scripts/generate-cursor-symlinks.sh

copilot-symlinks:
	@bash scripts/generate-copilot-symlinks.sh

junie-symlinks:
	@bash scripts/generate-junie-symlinks.sh

opencode-symlinks:
	@bash scripts/generate-opencode-symlinks.sh

symlinks: claude-symlinks cursor-symlinks copilot-symlinks junie-symlinks opencode-symlinks

# Replace with the stack's lint + typecheck + test commands once it is chosen
checks:
	@echo "No application checks yet"

verify:
	@bash scripts/verify.sh
	@$(MAKE) --no-print-directory checks
