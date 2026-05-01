# snapshot-and-rollback Specification

## Purpose
TBD - created by archiving change add-guarded-auto-mutation-loop. Update Purpose after archive.
## Requirements
### Requirement: Snapshot before mutation
The system SHALL snapshot every target file before applying an automatic mutation.

#### Scenario: Patch targets existing files
- **WHEN** a patch targets existing files
- **THEN** the system SHALL copy each original file into a snapshot directory before writing changes.

#### Scenario: Patch creates new files
- **WHEN** a patch creates new files
- **THEN** the rollback manifest SHALL record those files as newly created so rollback can remove them if needed.

### Requirement: Rollback manifest
The system SHALL create a rollback manifest for every applied automatic mutation.

#### Scenario: Mutation is applied
- **WHEN** the executor applies a patch
- **THEN** it SHALL write a rollback manifest with original paths, snapshot paths, created files, deleted files, and restore instructions.

### Requirement: Rollback on eval failure
The system SHALL restore snapshots when post-apply evals fail.

#### Scenario: Eval fails after apply
- **WHEN** any required eval fails after a patch is applied
- **THEN** the system SHALL rollback changed files, mark the mutation discarded, and notify Pi Learnings.

