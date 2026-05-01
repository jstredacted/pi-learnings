## ADDED Requirements

### Requirement: Recent session digest
The system SHALL build a bounded recent-session digest from Pi session JSONL files, correction memory, run ledgers, mutation ledgers, and Pi Learnings logs.

#### Scenario: Digest is built
- **WHEN** a DGM cycle starts with session mining enabled
- **THEN** the system SHALL write a digest containing source files, time window, notable user corrections, failed tool calls, repeated blockers, and skipped items.

#### Scenario: Digest cost cap is reached
- **WHEN** the configured file count, byte count, or time window cap is reached
- **THEN** the system SHALL stop scanning and record the cap in the digest metadata.

### Requirement: Friction extraction
The system SHALL extract structured friction events from the recent-session digest.

#### Scenario: Repeated correction appears
- **WHEN** the digest contains repeated user corrections or recurring agent mistakes
- **THEN** the system SHALL write friction events with motif ID, source evidence, severity, trigger prompt, bad pattern, and suggested eval strategy.

### Requirement: Replay scenario generation
The system SHALL convert eligible friction events into replay scenario JSON files.

#### Scenario: Friction is replayable
- **WHEN** a friction event includes a trigger prompt, bad response pattern, and expected behavior pattern
- **THEN** the system SHALL create or update a replay scenario linked to the source event and motif.
