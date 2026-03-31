check-nix-perms:
	@if [ -d /nix ] && ! [ -w /nix ]; then \
	  echo "[WARNING] /nix is not writable by user $$(id -u -n). Nix may fail in single-user mode."; \
	  ls -ld /nix; \
	  exit 1; \
	fi
SHELL := /bin/bash
.ONESHELL:

VENV_DIR ?= .venv
CODE_DIR ?= code
TEST_DIR ?= $(CODE_DIR)/tests
PAPER_DIR ?= paper
PAPER_MAIN ?= main.tex

UV ?= uv
NIX_SHELL ?= nix-shell
PYTHON ?= $(VENV_DIR)/bin/python
GIT ?= git

UV_SYNC_EXTRAS ?= --extra dev
UV_SYNC_NO_PROJECT ?= --no-install-project
UV_SYNC_FROZEN = $(UV) sync --frozen $(UV_SYNC_EXTRAS) $(UV_SYNC_NO_PROJECT)
ACTIVATE_RCFILE_TEMPLATE = [ -f /etc/bash.bashrc ] && . /etc/bash.bashrc\n[ -f ~/.bashrc ] && . ~/.bashrc\n. "%s/bin/activate"\n

.PHONY: env dep activate fmt lint typecheck test check shell verify verify-lock clean paper

env e:
	@set -euo pipefail
	@$(MAKE) dep verify
	@if [ "$$GITHUB_ACTIONS" != "true" ]; then \
	  $(MAKE) activate; \
	fi

activate:
	@exec $(SHELL) --rcfile <(printf '$(ACTIVATE_RCFILE_TEMPLATE)' "$(VENV_DIR)") -i

dep:
	@set -euo pipefail
	@$(UV_SYNC_FROZEN)

fmt:
	@$(PYTHON) -m ruff format .
	@$(PYTHON) -m ruff check --fix .

lint:
	@$(PYTHON) -m ruff format --check .
	@$(PYTHON) -m ruff check .

typecheck:
	@find $(CODE_DIR) -name '*.py' | grep -q . && $(PYTHON) -m mypy $(CODE_DIR) || (echo "No Python files to typecheck." && true)
	

test:
	@$(PYTHON) -m pytest -q $(TEST_DIR)

check: lint typecheck 

shell:
	@exec $(NIX_SHELL)

verify: verify-lock

verify-lock:
	@set -euo pipefail
	@$(UV) lock --locked

paper p:
	@set -euo pipefail
	$(MAKE) check-nix-perms
	@mkdir -p $(PAPER_DIR)/build
	@$(NIX_SHELL) --run 'cd $(PAPER_DIR) && tectonic $(PAPER_MAIN)'

clean:
	@$(GIT) clean -Xdfq