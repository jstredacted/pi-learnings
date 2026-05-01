# candidate-mutation-review Specification

## Purpose
TBD - created by archiving change add-pi-learnings-supervised-self-learning. Update Purpose after archive.
## Requirements
### Requirement: Candidate package
The system SHALL create a candidate package for any proposed mutation or durable learning opportunity that requires review.

#### Scenario: Candidate is created
- **WHEN** the scout returns a non-null candidate object
- **THEN** the cycle SHALL create `~/.pi/agent/state/pi-learnings/candidates/<candidateId>/` with proposal metadata.

### Requirement: Approval-required mutation mode
The system SHALL require Justin approval before any candidate can modify live Pi files or runtime configuration.

#### Scenario: Candidate passes future evals
- **WHEN** a candidate has passing eval evidence
- **THEN** the system SHALL notify Justin and wait for explicit approval instead of auto-applying the change.

#### Scenario: Candidate targets forbidden area
- **WHEN** a candidate proposes credential, auth, shell profile, destructive command, or provider secret changes
- **THEN** the system SHALL mark it as blocked or high-risk and SHALL NOT apply it automatically.

### Requirement: Mutation ledger
The system SHALL maintain an append-only mutation ledger for applied mutations separate from candidate proposals.

#### Scenario: Candidate is only proposed
- **WHEN** a candidate has not been approved or applied
- **THEN** it SHALL appear in candidate ledgers but SHALL NOT be recorded as an applied mutation.

