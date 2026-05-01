# keep-discard-archive Specification

## Purpose
TBD - created by archiving change add-guarded-auto-mutation-loop. Update Purpose after archive.
## Requirements
### Requirement: Candidate archive
The system SHALL archive every candidate that reaches patch generation, apply, keep, discard, or rollback.

#### Scenario: Candidate is processed
- **WHEN** a candidate is generated or acted on
- **THEN** the system SHALL write an archive folder with candidate metadata, evidence paths, patch data, risk report, eval results, decision, and summary.

### Requirement: Keep decision
The system SHALL mark a mutation kept only after successful apply and passing evals.

#### Scenario: Mutation passes evals
- **WHEN** a mutation is applied and all required evals pass
- **THEN** the system SHALL write a keep decision and append an applied/kept mutation ledger entry.

### Requirement: Discard decision
The system SHALL mark a candidate discarded when risk gate blocks it, patch generation fails, or evals fail.

#### Scenario: Candidate cannot be safely applied
- **WHEN** the risk gate blocks a candidate or patch generation fails
- **THEN** the system SHALL write a discard decision with reasons and notify if manual review is required.

### Requirement: Chronological archive naming
Archive records SHALL be chronologically sortable.

#### Scenario: Archive record is written
- **WHEN** a candidate decision is archived
- **THEN** the archive folder name SHALL include timestamp and decision such as `<timestamp>_keep`, `<timestamp>_discard`, or `<timestamp>_rollback`.

