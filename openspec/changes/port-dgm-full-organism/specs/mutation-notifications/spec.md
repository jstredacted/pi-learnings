## MODIFIED Requirements

### Requirement: Mutation stage notifications
The system SHALL send Pi Learnings notifications for important mutation and DGM organism stages.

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
Mutation and DGM notifications SHALL reference persisted archive, branch, replay, stepping-stone, or ledger records.

#### Scenario: Notification is delivered
- **WHEN** Pi Learnings sends a mutation or DGM notification
- **THEN** the event payload SHALL include run ID, candidate ID when present, archive path when present, decision, and summary path.

### Requirement: Notification sound class
The system SHALL use Pi Learnings review/applied/failure sound classes for mutation and DGM events.

#### Scenario: Mutation is kept
- **WHEN** a mutation is kept after passing evals
- **THEN** the notification SHALL use the review/applied sound class rather than generic Pi completion sounds.

## ADDED Requirements

### Requirement: DGM-specific notification states
The system SHALL notify for branch promotion, replay infra failure clusters, exploration summaries, and stepping-stone saves when those events require operator awareness.

#### Scenario: Exploration produces manual-review candidate
- **WHEN** an exploration cycle creates a higher-risk candidate or stepping stone
- **THEN** Pi Learnings SHALL notify Justin with the branch or archive path and recommended review action.
