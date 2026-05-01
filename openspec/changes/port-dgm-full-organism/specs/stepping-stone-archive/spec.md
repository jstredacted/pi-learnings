## ADDED Requirements

### Requirement: Stepping stone capture
The system SHALL preserve discarded, rolled-back, and non-promoted variants as stepping stones when they contain a concrete hypothesis or reusable diff.

#### Scenario: Mutation is discarded
- **WHEN** finalization discards a mutation after patch generation or eval
- **THEN** the system SHALL write a stepping-stone record with hypothesis, changed files, diffs, eval results, discard reason, and potential future value.

### Requirement: Stepping stone reuse
The system SHALL expose recent stepping stones to exploration cycles as optional inspiration.

#### Scenario: Exploration cycle starts
- **WHEN** an exploration cycle begins
- **THEN** the system SHALL include a bounded set of recent stepping stones in the exploration context.

### Requirement: Stepping stone retention
The system SHALL prevent unbounded stepping-stone growth.

#### Scenario: Stepping stones exceed retention policy
- **WHEN** stepping stones are older than the configured retention window or exceed the configured count
- **THEN** the system SHALL prune or mark them cold while preserving ledger summaries.
