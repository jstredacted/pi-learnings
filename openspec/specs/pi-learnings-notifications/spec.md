# pi-learnings-notifications Specification

## Purpose
TBD - created by archiving change add-pi-learnings-supervised-self-learning. Update Purpose after archive.
## Requirements
### Requirement: Separate Pi Learnings notification identity
The system SHALL provide a native macOS app named Pi Learnings with bundle ID `com.justin.pi-learnings`, separate from Pi Notifications.

#### Scenario: App receives learning event
- **WHEN** a valid learning event is sent to `/tmp/pi-learnings.sock`
- **THEN** Pi Learnings SHALL process the event under its own app identity and SHALL NOT use the Pi Notifications bundle ID or socket.

#### Scenario: Notification permission is independent
- **WHEN** macOS displays notification settings
- **THEN** Pi Learnings SHALL appear as a separate notification source from Pi Notifications.

### Requirement: Learning event protocol
The system SHALL accept newline-delimited JSON learning events that include run identity, title, summary, severity, and routing metadata.

#### Scenario: Valid event is delivered
- **WHEN** an event includes `runId`, `kind`, `title`, and `summary`
- **THEN** Pi Learnings SHALL store it in memory and deliver a native notification unless the kind is a no-op scout result.

#### Scenario: Malformed event is received
- **WHEN** the socket receives malformed JSON
- **THEN** Pi Learnings SHALL log the parse failure and continue listening for future events.

### Requirement: Notification ledger
The system SHALL append every attempted notification event to `~/.pi/agent/state/pi-learnings/notifications.jsonl`.

#### Scenario: Notification app is not running
- **WHEN** the cycle emits a notification while `/tmp/pi-learnings.sock` is unavailable
- **THEN** the event SHALL still be written to `notifications.jsonl` with socket error details logged separately.

