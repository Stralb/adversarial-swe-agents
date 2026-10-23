# Issue-linked pull request security study

This repository contains the code used to collect and inspect GitHub issue-linked pull requests, identify scanner findings, and compare affected workflows with matched controls.

The original project focused on adversarial bug reports and coding agents. That literature work is still in `paper/`. The implemented study is observational: a scanner finding does not establish that an issue was malicious or that a vulnerability was exploitable.

## What's here

- `src/`: GitHub collection, issue linking, filtering, scanning, and database code.
- `scripts/`: collection commands, exports, and scan utilities.
- `analysis/`: matched comparisons and checks on cohort membership.
- `data/`: aggregate tables and recorded cohort counts.
- `tests/`: regression tests for the miner and analyses.
- `ui/`: review interface for collected cases.
- `paper/`: earlier literature review material, not the current results manuscript.

## Start here

Use Python 3.11 or newer. From the repository root:

```bash
python3 -m venv .venv
. .venv/bin/activate
make setup
make check
```

`make check` runs syntax checks, aggregate analysis checks, and a tested subset of the miner tests. It does not connect to GitHub or run scanners.

To install the full miner's Python dependencies, run `make install`. Collection requires a GitHub token and a separate database. Check `config.yml`, `src/settings.py`, and `Makefile` before running `make collect` or `make scan`. External scanners, including CodeQL and Trivy, must be installed separately.

## Study results

The recorded study includes 3,809 linked workflows, of which 192 met its scanner-positive criterion. The matched comparison contains 190 pairs (115 from the same repository).

```bash
python3 -m analysis.reproduce_matched --check
```

That command recalculates eight paired tests from the supplied aggregate tables and checks the ninth against its historical reported value. The original per-case CSV, final SQLite database, and exact historical scanner environments are not included.

See [methods](docs/methods.md) for the study design and [reproducibility](docs/reproducibility.md) for the remaining source and execution limits.
