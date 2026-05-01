# auto-apply-low-risk Specification

## Purpose
TBD - created by archiving change add-guarded-auto-mutation-loop. Update Purpose after archive.
## Requirements
### Requirement: Auto-apply low-risk mode
The system SHALL support an `auto-apply-low-risk` mode that can apply safe, allowlisted, testable mutations without manual approval.

#### Scenario: Low-risk candidate passes all gates
- **WHEN** mode is `auto-apply-low-risk` and a candidate passes patch generation, risk gate, snapshot, apply, and evals
- **THEN** the system SHALL keep the mutation and notify Justin.

#### Scenario: Candidate requires manual review
- **WHEN** a candidate is medium/high risk, non-allowlisted, protected, destructive, or untestable
- **THEN** the system SHALL not auto-apply and SHALL notify Justin that manual review is required.

### Requirement: Manual mode fallback
The system SHALL allow returning to `supervised-candidate` mode.

#### Scenario: Auto-apply is disabled
- **WHEN** mode is `supervised-candidate`
- **THEN** the system SHALL generate candidates and notifications but SHALL NOT auto-apply mutations.

### Requirement: Mutation limit
The system SHALL enforce a configurable maximum number of auto-applied mutations per cycle.

#### Scenario: Max mutation count reached
- **WHEN** the cycle has already auto-applied the configured maximum number of mutations
- **THEN** remaining candidates SHALL be deferred or manual-review.

