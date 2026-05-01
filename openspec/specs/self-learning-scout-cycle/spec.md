# self-learning-scout-cycle Specification

## Purpose
TBD - created by archiving change add-pi-learnings-supervised-self-learning. Update Purpose after archive.
## Requirements
### Requirement: GPT 5.5 xhigh scout cycle
The system SHALL support a scheduled scout cycle using `openai-codex/gpt-5.5` with `xhigh` thinking.

#### Scenario: Real scout run
- **WHEN** the cycle runs without dry-run flags and LLM scouting is enabled
- **THEN** it SHALL invoke Pi with the configured GPT 5.5 xhigh model and store the raw scout output.

#### Scenario: Dry run
- **WHEN** the cycle runs with `--no-llm` or `PI_LEARNINGS_NO_LLM=1`
- **THEN** it SHALL collect evidence and write ledgers without invoking the LLM scout.

### Requirement: Scout output is machine-readable
The scout SHALL be prompted to return JSON describing whether the run found an interesting learning signal.

#### Scenario: Valid scout JSON
- **WHEN** the scout returns valid JSON
- **THEN** the cycle SHALL write `scout.json`, `summary.md`, and append the result to `runs.jsonl`.

#### Scenario: Invalid scout JSON
- **WHEN** the scout output cannot be parsed as JSON
- **THEN** the cycle SHALL preserve the raw output and classify the run as needing review.

### Requirement: No silent mutation
The scout cycle SHALL NOT apply file edits, config changes, or shell changes to live Pi.

#### Scenario: Candidate is proposed
- **WHEN** the scout proposes a candidate mutation
- **THEN** the cycle SHALL create a candidate package and notify Justin, but SHALL NOT apply the mutation.

