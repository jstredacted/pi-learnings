## MODIFIED Requirements

### Requirement: GPT 5.5 xhigh scout cycle
The system SHALL support a scheduled DGM-style self-learning cycle using `openai-codex/gpt-5.5` with `xhigh` thinking for model-backed scout, builder, critic, or evaluator stages when those stages are enabled and within cost caps.

#### Scenario: Real DGM scout run
- **WHEN** the cycle runs without dry-run flags and LLM scouting is enabled
- **THEN** it SHALL invoke Pi with the configured GPT 5.5 xhigh model, store raw model outputs for each invoked stage, and preserve machine-readable stage summaries.

#### Scenario: Dry run
- **WHEN** the cycle runs with `--no-llm` or `PI_LEARNINGS_NO_LLM=1`
- **THEN** it SHALL collect evidence, run deterministic DGM stages that do not require an LLM, and write ledgers without invoking model-backed scout, builder, critic, or replay stages.

### Requirement: Scout output is machine-readable
The scout SHALL be prompted to return JSON describing whether the run found an interesting learning signal, DGM mode, evidence references, candidate intent, and required downstream stages.

#### Scenario: Valid scout JSON
- **WHEN** the scout returns valid JSON
- **THEN** the cycle SHALL write `scout.json`, `summary.md`, DGM stage artifacts, and append the result to `runs.jsonl`.

#### Scenario: Invalid scout JSON
- **WHEN** the scout output cannot be parsed as JSON
- **THEN** the cycle SHALL preserve the raw output, classify the run as needing review, and SHALL NOT proceed to builder or auto-apply stages.

### Requirement: No silent mutation
The scout itself SHALL NOT apply file edits, config changes, or shell changes to live Pi; mutations SHALL only occur through the gated patch-generation, risk, snapshot, eval, and finalizer pipeline.

#### Scenario: Candidate is proposed
- **WHEN** the scout proposes a candidate mutation
- **THEN** the cycle SHALL create a candidate package and route it through DGM builder, critic, risk, eval, and notification stages before any mutation is kept.

## ADDED Requirements

### Requirement: Exploit/explore interleaving
The system SHALL run exploitation cycles by default and exploration cycles on the configured cadence.

#### Scenario: Sixth cycle starts
- **WHEN** the cycle counter reaches the configured exploration interval
- **THEN** the system SHALL run exploration mode and reset or advance the counter according to config.

### Requirement: DGM stage ledger
The system SHALL write stage-level ledger records for digest, friction, scout, builder, critic, evaluator, finalizer, archive, and notification stages.

#### Scenario: DGM cycle completes
- **WHEN** a DGM cycle completes or aborts
- **THEN** the system SHALL record which stages ran, skipped, failed, or were cost-capped.
