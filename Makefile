.DEFAULT_GOAL := help

# This site's fixed local dev port. Every arc42 site has its own so their dev
# servers can run side by side; see raw/port-assignment.md in meta.arc42.org.
# Changing it here is not enough: docker-compose.yml and the Dockerfile pass
# the same number to Jekyll so its startup banner names the real port.
SITE_PORT ?= 4230

.PHONY: help dev build stop site check check-links check-brand check-wild-groups check-wild-fields check-structure check-system-fields check-review check-sections check-mermaid check-external clean install update shell logs new-system

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

dev: ## Start the local Jekyll dev server with live reload (http://localhost:4230)
	@echo "==> Open http://localhost:$(SITE_PORT)  (NOT http://0.0.0.0:$(SITE_PORT) — Firefox refuses to connect to 0.0.0.0)"
	@holder=$$(docker ps --filter "publish=$(SITE_PORT)" --format '{{.Names}}'); \
	if [ -n "$$holder" ]; then \
		echo "==> Port $(SITE_PORT) is already in use by another container: $$holder"; \
		echo "==> That's likely a dev server from a sibling arc42 site repo. Stop it first, e.g.:"; \
		echo "==>   docker stop $$holder"; \
		exit 1; \
	fi
	docker compose up --build

build: ## Build the Docker dev image (examples-arc42-site:latest) from the Gemfile-pinned gems
	docker compose build

stop: ## Stop and remove the running dev container
	docker compose down

site: build ## Generate the static site into _site/
	docker compose run --rm jekyll bundle exec jekyll build

check: check-brand check-wild-groups check-wild-fields check-structure check-system-fields check-review check-sections check-mermaid ## Run every check that does not need a build (brand deny-list, in-the-wild grouping and fields, example structure and provenance, system front matter, review notes, section routes, Mermaid alt text)

check-brand: ## Enforce the ADR-0003 retired-hex deny-list and the one-hue rule
	sh scripts/check-brand.sh

check-wild-groups: ## Every in-the-wild entry must name a run that exists
	sh scripts/check-wild-groups.sh

check-wild-fields: ## Every in-the-wild entry has a known kind and an intact facet list
	sh scripts/check-wild-fields.sh

check-structure: ## Every example has an index.md, a matching permalink, 12 sections (or 0 if upcoming), provenance keys, and _originals not originals
	sh scripts/check-structure.sh

check-system-fields: ## Every system's index.md has the tile fields, ≤3 decisions, and well-formed keywords
	sh scripts/check-system-fields.sh

check-review: ## Every review-note marker pairs with one _data/reviews entry, and every note is signed
	sh scripts/check-review.sh

check-sections: ## The twelve /sections/ routes match _systems/_TEMPLATE/, and every highlight names a real section
	sh scripts/check-sections.sh

check-mermaid: ## Every ```mermaid block is closed and followed by an {: alt="..."} line
	sh scripts/check-mermaid.sh

check-links: site ## Validate internal links, images, and HTML in the built _site (html-proofer)
	docker compose run --rm jekyll bundle exec htmlproofer ./_site --disable-external --allow-hash-href

# Deliberately NOT a dependency of `check` or `check-links`. Everything it
# tests belongs to somebody else, so it must never be able to fail a build or
# block a merge. Run it by hand, or from a scheduled job that opens an issue.
check-external: ## Check that every off-site URL in _data/in-the-wild.yml still resolves
	sh scripts/check-external-links.sh

clean: ## Remove generated _site AND the Docker cache volumes (a true reset)
	-docker compose run --rm jekyll rm -rf _site .jekyll-metadata
	-rm -rf _site .jekyll-metadata
	@# .jekyll-cache and .sass-cache are named Docker volumes (see
	@# docker-compose.yml), not host directories or plain files inside the
	@# container — they are mount points, so `rm -rf` on them always fails on
	@# the directory itself with "Device or resource busy", from the host or
	@# from inside the container. `docker compose down -v` is the only way to
	@# actually remove a named volume; that is the real cache wipe.
	-docker compose down -v --remove-orphans

install: build ## Install/refresh gems into the dev image after editing the Gemfile
	docker compose run --rm jekyll bundle install

update: build ## Update gems to their latest allowed versions (rewrites Gemfile.lock)
	docker compose run --rm jekyll bundle update

shell: build ## Open a shell inside the dev container for debugging
	docker compose run --rm jekyll bash

logs: ## Tail logs from the running dev container
	docker compose logs -f jekyll

new-system: ## Scaffold a new example: make new-system SLUG=my-system
	@test -n "$(SLUG)" || { echo "usage: make new-system SLUG=my-system" >&2; exit 1; }
	@test ! -d "_systems/$(SLUG)" || { echo "_systems/$(SLUG) already exists" >&2; exit 1; }
	cp -r _systems/_TEMPLATE "_systems/$(SLUG)"
	@# The landing page is the only file that needs its permalink rewritten;
	@# every other file derives its system from the directory name.
	sed -i.bak 's|/systems/TEMPLATE/|/systems/$(SLUG)/|' "_systems/$(SLUG)/index.md"
	@rm -f "_systems/$(SLUG)/index.md.bak"
	@echo "==> _systems/$(SLUG) created. Edit index.md first — its front matter IS the dashboard tile."
