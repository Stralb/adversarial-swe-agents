PYTHON ?= python3

.PHONY: help setup install check test collect scan ui

help:
	@printf 'setup    Install dependencies for offline checks\n'
	@printf 'install  Install the miner Python dependencies\n'
	@printf 'check    Run offline checks and selected tests\n'
	@printf 'test     Run selected miner unit tests\n'
	@printf 'collect  Collect issue-linked pull requests\n'
	@printf 'scan     Scan the configured cases\n'
	@printf 'ui       Launch the case review interface\n'

setup:
	$(PYTHON) -m pip install pytest requests PyYAML python-dotenv packaging langdetect

install:
	$(PYTHON) -m pip install -r requirements.txt

check:
	$(PYTHON) -m compileall -q src scripts analysis ui tests
	$(PYTHON) -m analysis.matched_results --check
	$(PYTHON) -m analysis.cohort_lineage audit-recorded
	$(PYTHON) -m unittest discover -s tests -p 'test_matched_results.py' -v
	$(MAKE) test

test:
	$(PYTHON) -m pytest -q tests/test_ai_markers.py tests/test_dependency_diff.py tests/test_issue_linker.py tests/test_upstream_features.py tests/test_filters.py tests/test_tool_applicability.py

collect:
	$(PYTHON) scripts/ensure_db.py
	$(PYTHON) scripts/collect.py

scan:
	$(PYTHON) scripts/ensure_db.py
	$(PYTHON) scripts/scan.py

ui:
	$(PYTHON) -m streamlit run ui/app.py
