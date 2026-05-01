## ADDED Requirements

### Requirement: Genome branch snapshots
The system SHALL maintain named genome branches as file-content snapshots with metadata, eval history, and lineage.

#### Scenario: Branch snapshot is created
- **WHEN** the system creates or updates a branch snapshot
- **THEN** it SHALL store target file paths, contents or hashes, file modes, created time, parent branch, and latest eval summary.

### Requirement: Branch activation safety
The system SHALL snapshot the current live genome before activating a branch.

#### Scenario: Branch is activated
- **WHEN** a branch activation is requested
- **THEN** the system SHALL create a rollback snapshot, restore branch files, validate target hashes, and record the activation in branch history.

### Requirement: Branch promotion
The system SHALL promote a branch to main only when promotion criteria are satisfied.

#### Scenario: Branch outperforms main
- **WHEN** a branch has passing required evals and a fitness score above main by the configured threshold
- **THEN** the system SHALL allow promotion and SHALL record the promotion decision.
