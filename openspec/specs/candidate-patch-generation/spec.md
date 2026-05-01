# candidate-patch-generation Specification

## Purpose
TBD - created by archiving change add-guarded-auto-mutation-loop. Update Purpose after archive.
## Requirements
### Requirement: Patch package generation
The system SHALL generate a patch package for actionable scout candidates before any mutation is applied.

#### Scenario: Candidate is actionable
- **WHEN** the scout returns a candidate with low or medium risk and a concrete proposed change
- **THEN** the system SHALL create a patch package containing candidate metadata, intended files, proposed diff or file-operation plan, hypothesis, and eval plan.

#### Scenario: Candidate is not actionable
- **WHEN** the scout returns a vague, duplicate, untestable, or purely theoretical candidate
- **THEN** the system SHALL not generate an auto-apply patch and SHALL record the candidate as discarded or manual-review.

### Requirement: Patch generation is separate from scout diagnosis
The scout SHALL NOT directly mutate files; patch generation SHALL run as a separate step after candidate creation.

#### Scenario: Scout finds issue
- **WHEN** the scout identifies an improvement opportunity
- **THEN** it SHALL write candidate intent first, and the patch-generation step SHALL decide whether to create a concrete patch package.

### Requirement: Patch package audit fields
Patch packages SHALL include enough metadata to explain what will change and why.

#### Scenario: Patch package is created
- **WHEN** a patch package is written
- **THEN** it SHALL include candidate ID, run ID, hypothesis, proposed change, target files, risk, eval plan, generated patch, and generation model metadata.

