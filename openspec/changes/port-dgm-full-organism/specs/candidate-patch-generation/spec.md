## MODIFIED Requirements

### Requirement: Patch package generation
The system SHALL generate a patch package for actionable scout candidates before any mutation is applied, including DGM builder output and critic feedback when enabled.

#### Scenario: Candidate is actionable
- **WHEN** the scout returns a candidate with permitted risk, concrete proposed change, and measurable eval plan
- **THEN** the system SHALL create a patch package containing candidate metadata, intended files, proposed diff or file-operation plan, hypothesis, eval plan, builder metadata, and critic result.

#### Scenario: Candidate is not actionable
- **WHEN** the scout returns a vague, duplicate, untestable, policy-blocked, or purely theoretical candidate
- **THEN** the system SHALL not generate an auto-apply patch and SHALL record the candidate as discarded, stepping-stone, deferred, or manual-review.

### Requirement: Patch generation is separate from scout diagnosis
The scout SHALL NOT directly mutate files; patch generation SHALL run as a separate builder step after candidate creation and before critic/risk review.

#### Scenario: Scout finds issue
- **WHEN** the scout identifies an improvement opportunity
- **THEN** it SHALL write candidate intent first, and the builder step SHALL decide whether to create a concrete patch package.

### Requirement: Patch package audit fields
Patch packages SHALL include enough metadata to explain what will change, why, how it will be evaluated, and whether the evaluator or genome is being mutated.

#### Scenario: Patch package is created
- **WHEN** a patch package is written
- **THEN** it SHALL include candidate ID, run ID, DGM mode, hypothesis, proposed change, target files, risk tier, eval plan, generated patch, generation model metadata, critic notes, novelty score, and expected rollback path.

## ADDED Requirements

### Requirement: Controlled file creation
The builder SHALL support creating new files only in allowlisted DGM, prompt, skill, eval, or documentation directories and only when risk gates permit.

#### Scenario: Builder proposes a new skill file
- **WHEN** the builder proposes creating a new skill or eval file
- **THEN** the patch package SHALL include full file contents, target risk tier, validation command, and manual-review requirement if not low-risk.
