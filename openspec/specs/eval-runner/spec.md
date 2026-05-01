# eval-runner Specification

## Purpose
TBD - created by archiving change add-guarded-auto-mutation-loop. Update Purpose after archive.
## Requirements
### Requirement: Deterministic eval runner
The system SHALL run deterministic evals after an automatic mutation and before keep/discard.

#### Scenario: Self-learning runner changes
- **WHEN** a mutation changes files under `/Users/justin/.pi/agent/self-learning/`
- **THEN** the eval runner SHALL run `run-cycle.ts --no-llm` and require it to pass.

#### Scenario: Pi Learnings Swift app changes
- **WHEN** a mutation changes files under `/Users/justin/Repositories/Personal/pi-learnings/Sources/PiLearnings/`
- **THEN** the eval runner SHALL run Swift release build and require it to pass.

#### Scenario: OpenSpec artifacts change
- **WHEN** a mutation changes OpenSpec artifacts
- **THEN** the eval runner SHALL run OpenSpec validation for the active change and require it to pass.

### Requirement: Eval results are recorded
The system SHALL write eval results to the candidate archive.

#### Scenario: Eval runner completes
- **WHEN** evals finish
- **THEN** the system SHALL write command, exit code, stdout/stderr tail, duration, and pass/fail status to `eval-after.json`.

### Requirement: Failed eval blocks keep
A mutation SHALL NOT be kept when required evals fail.

#### Scenario: Required eval fails
- **WHEN** any required eval fails
- **THEN** the system SHALL discard or rollback the mutation and SHALL NOT mark it kept.

