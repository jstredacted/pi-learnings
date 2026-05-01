## ADDED Requirements

### Requirement: Ambient cycle status display
The Pi Learnings native app SHALL include ambient cycle status in the dropdown menu without sending notifications for routine countdown updates.

#### Scenario: Countdown updates
- **WHEN** the countdown changes during normal polling or while the dropdown menu is open
- **THEN** Pi Learnings SHALL update the visible menu display at seconds-level precision and SHALL NOT deliver a native notification.

#### Scenario: Severity changes
- **WHEN** learning severity changes while schedule state is available
- **THEN** Pi Learnings SHALL preserve the severity icon behavior without adding countdown text to the macOS status item.
