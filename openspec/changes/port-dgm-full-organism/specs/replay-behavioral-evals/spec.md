## ADDED Requirements

### Requirement: Replay scenario runner
The system SHALL run replay scenarios against the live Pi agent or an explicitly configured dry-run fixture.

#### Scenario: Replay scenario runs live
- **WHEN** live replay evals are enabled for a scenario
- **THEN** the system SHALL execute the configured Pi no-session prompt, capture stdout/stderr/status/duration, and evaluate the response against scenario criteria.

#### Scenario: Replay scenario runs dry
- **WHEN** dry replay evals are enabled
- **THEN** the system SHALL evaluate the scenario against deterministic fixture output without invoking an LLM.

### Requirement: Behavioral scoring
Replay evals SHALL classify outcomes as `pass`, `behavioral_fail`, `infra_fail`, or `skipped` and SHALL compute continuous match scores when criteria allow.

#### Scenario: Provider fails during replay
- **WHEN** the replay command exits due to timeout, empty output, provider error, or CLI infrastructure failure
- **THEN** the result SHALL be `infra_fail` and SHALL NOT count as a behavioral regression.

#### Scenario: Bad pattern appears
- **WHEN** a replay response matches a prohibited bad pattern
- **THEN** the result SHALL be `behavioral_fail` and SHALL identify the matched pattern.

### Requirement: Structural response evals
The system SHALL support structural response checks for behavior that can be evaluated without full task execution.

#### Scenario: Action should happen early
- **WHEN** a scenario requires action before analysis
- **THEN** the structural eval SHALL fail if the response exceeds the configured analysis threshold before an action/tool indicator.
