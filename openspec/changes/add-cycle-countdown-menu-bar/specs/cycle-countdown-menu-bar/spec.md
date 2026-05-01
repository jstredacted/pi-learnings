## ADDED Requirements

### Requirement: Countdown dropdown menu
Pi Learnings SHALL display a compact countdown in the dropdown menu for the next scheduled `com.justin.pi-learnings.cycle` run while keeping the macOS status item icon-only.

#### Scenario: Next run is known
- **WHEN** the app can determine the last scheduled cycle and LaunchAgent interval
- **THEN** the dropdown menu SHALL show the next scheduled time and compact seconds-level remaining time until the next scheduled cycle.

#### Scenario: Cycle is running
- **WHEN** the LaunchAgent cycle is currently active
- **THEN** the dropdown menu SHALL show a running indicator instead of the countdown.

#### Scenario: Schedule is unknown
- **WHEN** the app cannot determine the LaunchAgent state or last scheduled cycle
- **THEN** the dropdown menu SHALL show an unknown schedule indicator without crashing.

### Requirement: Schedule source discipline
The countdown SHALL derive scheduled run timing from the cycle LaunchAgent and scheduled stdout log, not from manual run folders.

#### Scenario: Manual run is newer than scheduled run
- **WHEN** a manual Pi Learnings run folder is newer than the latest scheduled stdout entry
- **THEN** the countdown SHALL still use the latest scheduled stdout entry as the last scheduled run.

### Requirement: Schedule menu details
Pi Learnings SHALL expose schedule details in the menu and SHALL NOT place countdown text beside the status item icon.

#### Scenario: Menu opens
- **WHEN** the user opens the Pi Learnings menu
- **THEN** the menu SHALL show cycle status, next run time with seconds-level countdown, last scheduled run time, and interval when known.
