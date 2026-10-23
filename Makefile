PYTHON ?= python3

.PHONY: help setup install check test collect scan ui

help:
	@printf 'setup    Install dependencies for checks\n'
	@printf 'install  Install miner Python dependencies\n'
	@printf 'check    Run offline analysis and selected tests\n'
	@printf 'test     Run selected miner regression tests\n'
	@printf 'collect  Collect GitHub cases using config.yml\n'
	@printf 'scan     Run the configured scanners on collected cases\n'
	@printf 'ui       Start the case review interface\n'

setup:
	$(PYTHON) -m pip install pytest requests PyYAML python-dotenv packaging langdetect

install:
	$(PYTHON) -m pip install -r requirements.txt

check:
	$(PYTHON) -m compileall -q src scripts analysis ui tests
	$(PYTHON) -m analysis.reproduce_matched --check
	$(PYTHON) -m analysis.cluster_stage_lineage audit-recorded
	$(PYTHON) -m unittest discover -s tests -p 'test_reproduce_matched.py' -v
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
