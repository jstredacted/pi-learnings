# mutation-notifications Specification

## Purpose
TBD - created by archiving change add-guarded-auto-mutation-loop. Update Purpose after archive.
## Requirements
### Requirement: Mutation stage notifications
The system SHALL send Pi Learnings notifications for important mutation stages.

#### Scenario: Candidate is auto-applied and kept
- **WHEN** a low-risk mutation is applied and evals pass
- **THEN** Pi Learnings SHALL notify Justin with what changed, why, risk, eval result, archive path, and rollback availability.

#### Scenario: Mutation is rolled back
- **WHEN** a mutation is rolled back after failed evals
- **THEN** Pi Learnings SHALL notify Justin with failure reason, rollback status, and archive path.

#### Scenario: Candidate requires manual review
- **WHEN** a candidate is blocked from auto-apply by policy
- **THEN** Pi Learnings SHALL notify Justin that manual review is required and explain the blocking rule.

### Requirement: Notifications are audit-backed
Mutation notifications SHALL reference persisted archive or ledger records.

#### Scenario: Notification is delivered
- **WHEN** Pi Learnings sends a mutation notification
- **THEN** the event payload SHALL include run ID, candidate ID, archive path, decision, and summary path.

### Requirement: Notification sound class
The system SHALL use Pi Learnings review/applied/failure sound classes for mutation events.

#### Scenario: Mutation is kept
- **WHEN** a mutation is kept after passing evals
- **THEN** the notification SHALL use the review/applied sound class rather than generic Pi completion sounds.

