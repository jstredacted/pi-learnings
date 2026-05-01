## MODIFIED Requirements

### Requirement: Candidate archive
The system SHALL archive every candidate, DGM variant, branch decision, apply, keep, discard, rollback, or stepping-stone outcome that reaches patch generation or evaluation.

#### Scenario: Candidate is processed
- **WHEN** a candidate is generated or acted on
- **THEN** the system SHALL write an archive folder with candidate metadata, evidence paths, DGM stage outputs, patch data, risk report, eval results, decision, branch references, stepping-stone references, and summary.

### Requirement: Keep decision
The system SHALL mark a mutation kept only after successful apply, passing required evals, and satisfying configured fitness or non-regression thresholds.

#### Scenario: Mutation passes evals
- **WHEN** a mutation is applied and all required evals pass
- **THEN** the system SHALL write a keep decision and append an applied/kept mutation ledger entry.

### Requirement: Discard decision
The system SHALL mark a candidate discarded when risk gate blocks it, patch generation fails, critic rejects it, or required evals fail.

#### Scenario: Candidate cannot be safely applied
- **WHEN** the risk gate blocks a candidate, critic rejects it, or patch generation fails
- **THEN** the system SHALL write a discard decision with reasons, optionally save a stepping stone, and notify if manual review is required.

### Requirement: Chronological archive naming
Archive records SHALL be chronologically sortable and SHALL encode the decision class.

#### Scenario: Archive record is written
- **WHEN** a candidate decision is archived
- **THEN** the archive folder name SHALL include timestamp and decision such as `<timestamp>_keep`, `<timestamp>_discard`, `<timestamp>_rollback`, `<timestamp>_branch`, or `<timestamp>_stepping-stone`.
