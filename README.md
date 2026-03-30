# adversarial-swe-agents

## Overview

This repository supports an empirical study of adversarial bug reports targeting LLM software engineering agents. The project investigates how intentionally crafted adversarial inputs can alter agent reasoning, trajectory quality, and repository integrity during automated software maintenance tasks.

The core adversarial state transition studied in this work is:

$$
S \xrightarrow{I_{adv}} S_v
$$

where repository state $S$ transitions to a vulnerable state $S_v$ after processing adversarial input $I_{adv}$.

## Repository Layout

- [code/](code): Research code and evaluation logic.
- [paper/](paper): Manuscript source, figures, and bibliography.
- [.devcontainer/devcontainer.json](.devcontainer/devcontainer.json): Pinned container environment.
- [shell.nix](shell.nix): Pinned system tools for reproducible local/CI runs.
- [pyproject.toml](pyproject.toml) and [uv.lock](uv.lock): Python dependency specification and lockfile.
- [Makefile](Makefile): Canonical commands for setup, checks, and paper build.
- [.github/workflows/ci.yml](.github/workflows/ci.yml): CI jobs for code quality and paper build.

## Research Scope

The study is designed to:

1. Construct adversarial bug reports with controlled perturbations.
2. Measure trajectory-level effects on LLM agent behavior.
3. Characterize failure modes that produce vulnerable repository states.
4. Inform robust evaluation and mitigation strategies for agentic software workflows.

## Research Questions

$$
Q_1:\ \text{Attack Viability}
$$

$$
Q_2:\ \text{Defense Bypass}
$$

## Quick Start

1. Open this repository in VS Code Dev Containers (Dev Containers: Reopen in Container).
2. Run `make env` to install and verify the environment (or `make env-shell` to also open an activated shell).
3. Run `make check` to run linting, type checking, and tests.
4. Run `make paper` to compile [paper/main.tex](paper/main.tex#L1).
5. Extend experiments in [code/src](code/src).

## Reproducibility Model

The project enforces reproducibility at three layers:

1. Python dependencies are locked via [pyproject.toml](pyproject.toml) and [uv.lock](uv.lock).
2. System tools are pinned in [shell.nix](shell.nix).
3. Container image and features are pinned in [.devcontainer/devcontainer.json](.devcontainer/devcontainer.json).

## Dependency Groups

Optional dependency groups:

- `dev`: linting, typing, and test tooling.
- `experiments`: solver/runtime dependencies for adversarial experiment workflows.
- `plotting`: visualization libraries for analysis outputs.
- `paper`: reserved group for paper-adjacent Python tooling.

Install groups explicitly when needed:

- `uv sync --frozen --extra dev --extra experiments --extra plotting`

## Command Reference

- `make env`: install dependencies and verify lock consistency.
- `make env-shell`: install dependencies, verify lock consistency, and open an activated shell.
- `make dep`: sync Python dependencies.
- `make check`: run lint, static typing, and tests.
- `make verify`: validate lock consistency.
- `make paper`: build manuscript PDF with tectonic.
- `make shell`: open a pinned nix shell.
- `make clean`: remove local caches and build artifacts.

## Suggested Code Architecture

A recommended layout for scaling experiments is a layered design where data, attacks, agent harnesses, and evaluation are independently testable.

```text
code/
	src/
		configs/             # versioned experiment + model + attack configs
		data/
			loaders/           # benchmark/task ingestion
			schemas/           # Pydantic/dataclass contracts
		attacks/
			generators/        # prompt/issue mutation strategies
			constraints/       # safety + validity constraints
		agents/
			adapters/          # wrappers for SWE-agent, OpenHands, etc.
			sandboxes/         # isolated execution runners
			policies/          # tool-use constraints and guardrails
		orchestration/
			runner.py          # single entrypoint for batch experiments
			scheduler.py       # queueing / parallel workers
		telemetry/
			traces.py          # token/tool/event traces
			metrics.py         # success, exploit, recovery rates
		evaluation/
			scorers/           # task-specific grading logic
			stats/             # effect size, confidence intervals
		defense/
			detectors/         # adversarial pattern detection
			mitigations/       # input filtering, policy hardening
		reporting/
			tables.py
			plots.py
	tests/
		unit/
		integration/
		regression/
```

Design goals:

1. Reproducibility: all runs happen in the devcontainer with pinned toolchains.
2. Isolation: attack generation, agent execution, and scoring are cleanly separated.
3. Traceability: every run emits structured telemetry for post hoc analysis.
4. Comparability: adapters normalize different agents under one evaluation interface.

## Branching Policy

- No direct commits to `main`.
- Open PRs into `main` from branches named `feature/*`, `update/*`, or `bugfix/*`.
