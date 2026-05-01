# ghostty-learning-runtime Specification

## Purpose
TBD - created by archiving change add-pi-learnings-supervised-self-learning. Update Purpose after archive.
## Requirements
### Requirement: Ghostty-native notification click-through
Learning notifications SHALL include enough routing metadata to open the related run in Ghostty without Herdr.

#### Scenario: Summary path exists
- **WHEN** a user clicks a Pi Learnings notification with a `summaryPath`
- **THEN** Pi Learnings SHALL open Ghostty to the run directory and display the summary file.

#### Scenario: Session file exists
- **WHEN** a user clicks a Pi Learnings notification with a resumable Pi `sessionFile`
- **THEN** Pi Learnings SHALL prefer opening Ghostty with a Pi resume/session command for that session.

### Requirement: Herdr exclusion
The system SHALL NOT require Herdr for scheduling, routing, session display, or notification click-through.

#### Scenario: Herdr is not installed
- **WHEN** the self-learning cycle creates a learning event
- **THEN** the event SHALL remain reviewable through Ghostty and JSONL state files.

### Requirement: Route fallback
The system SHALL preserve manual fallback paths when Ghostty routing fails.

#### Scenario: Ghostty command fails
- **WHEN** the configured open command cannot launch Ghostty
- **THEN** the run summary and event metadata SHALL remain available in `~/.pi/agent/state/pi-learnings` for manual inspection.

