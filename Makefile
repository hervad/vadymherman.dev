# Short, memorable entry points. Claude and humans both use these,
# so the "how do I build this?" answer never drifts.
HUGO := ./.bin/hugo

.PHONY: help tools lint-tools lint lint-lock tool-hashes fonts serve build check precompress clean i18n-check ansible-deps ansible-check

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'

tools: ## Install pinned Hugo into ./.bin
	./scripts/install-tools.sh

lint-tools: ## Install the pinned lint tools into ./.bin (once, and after a version change)
	./scripts/install-tools.sh --with-lint

lint: ## Proofread scripts, workflows and Ansible roles; check that vault files are encrypted
	./scripts/lint.sh

lint-lock: ## Rebuild the ansible-lint lock file after editing scripts/lint/requirements.in (needs uv)
	uv pip compile --quiet --universal --python-version 3.12 --generate-hashes \
	  --custom-compile-command "make lint-lock" scripts/lint/requirements.in -o scripts/lint/requirements.txt

tool-hashes: ## Print SHA-256 lines for versions.env from the official release checksums
	./scripts/tool-hashes.sh

fonts: ## Re-download the self-hosted fonts into static/fonts (pinned SHA-256, ADR 0009)
	./scripts/fetch-fonts.sh

serve: ## Local preview with drafts at http://localhost:1313
	$(HUGO) server --buildDrafts --navigateToChanged

build: ## Production build into ./public
	$(HUGO) --minify --gc --cleanDestinationDir

check: ## Strict build: any Hugo warning (deprecations, missing templates, missing i18n keys) fails
	$(HUGO) --minify --gc --cleanDestinationDir --panicOnWarning --printI18nWarnings --printPathWarnings
	@python3 scripts/check-i18n.py
	@./scripts/fetch-fonts.sh --verify
	@echo "Page weights (bytes, uncompressed):"
	@find public -name '*.html' -printf '%s\t%p\n' | sort -rn | head -5

precompress: ## Pack the built pages as .br and .gz (after make check; needs brotli)
	./scripts/precompress.sh

i18n-check: ## Every UI string key must exist in every language
	python3 scripts/check-i18n.py

clean: ## Remove build output
	rm -rf public resources/_gen .hugo_build.lock

ansible-deps: ## Install the pinned Ansible collections into infra/ansible/collections
	cd infra/ansible && ansible-galaxy collection install -r requirements.yml -p collections

ansible-check: ## Dry-run the playbook against the server (shows the diff, changes nothing)
	cd infra/ansible && ansible-playbook -i inventory/production.yml playbooks/site.yml --check --diff
