## MODIFIED Requirements

### Requirement: Deterministic eval runner
The system SHALL run deterministic and configured DGM evals after an automatic mutation and before keep/discard.

#### Scenario: Self-learning runner changes
- **WHEN** a mutation changes files under `/Users/justin/.pi/agent/self-learning/`
- **THEN** the eval runner SHALL run `run-cycle.ts --no-llm` and any matching DGM dry-run evals and require them to pass.

#### Scenario: Pi Learnings Swift app changes
- **WHEN** a mutation changes files under `/Users/justin/Repositories/Personal/pi-learnings/Sources/PiLearnings/`
- **THEN** the eval runner SHALL run Swift release build and require it to pass.

#### Scenario: OpenSpec artifacts change
- **WHEN** a mutation changes OpenSpec artifacts
- **THEN** the eval runner SHALL run OpenSpec validation for the active change and require it to pass.

### Requirement: Eval results are recorded
The system SHALL write eval results to the candidate archive and DGM replay/eval result stores.

#### Scenario: Eval runner completes
- **WHEN** evals finish
- **THEN** the system SHALL write command, exit code, stdout/stderr tail, duration, pass/fail status, scoring details, infra-failure classification, and recommended action to `eval-after.json` or the DGM result file.

### Requirement: Failed eval blocks keep
A mutation SHALL NOT be kept when required evals fail, unless the only failures are classified as advisory infra failures and the configured finalizer allows deferral instead of rollback.

#### Scenario: Required eval fails
- **WHEN** any required behavioral, deterministic, structural, or policy eval fails
- **THEN** the system SHALL discard or rollback the mutation and SHALL NOT mark it kept.

## ADDED Requirements

### Requirement: Hybrid fitness scoring
The eval runner SHALL combine keyword, replay, structural, novelty, and deterministic eval signals into a candidate fitness report.

#### Scenario: Candidate improves continuous replay score
- **WHEN** a candidate improves replay score without regressing required deterministic evals
- **THEN** the finalizer SHALL be able to keep or recommend promotion according to configured thresholds.
