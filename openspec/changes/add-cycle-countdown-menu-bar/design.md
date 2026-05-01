## Context

Pi Learnings.app is a native macOS status item for the self-learning loop. The actual 4h cycle is run by a separate LaunchAgent labeled `com.justin.pi-learnings.cycle`; scheduled stdout is written to `~/.pi/agent/state/pi-learnings/logs/cycle-stdout.log`. Manual runs also create run folders, so the countdown must use LaunchAgent/scheduled-log state rather than the newest run folder.

## Goals / Non-Goals

**Goals:**
- Show a compact seconds-level countdown in the dropdown menu until the next 4h scheduled cycle.
- Show `RUN` in the dropdown while the LaunchAgent cycle is active.
- Add menu detail rows for current schedule status, next run plus remaining time, last scheduled run, and interval.
- Poll cheaply without invoking LLMs or changing the scheduled runner.

**Non-Goals:**
- Do not alter the 4h LaunchAgent schedule.
- Do not run the self-learning agent from the app.
- Do not notify on every countdown tick.
- Do not rely on manual run folders as schedule truth.

## Decisions

### 1. Add a Swift `CycleScheduleMonitor`

A new helper polls two sources:

1. `launchctl print gui/<uid>/com.justin.pi-learnings.cycle` for current active/not-running state and interval.
2. `~/.pi/agent/state/pi-learnings/logs/cycle-stdout.log` for the latest scheduled run summary path.

The monitor derives:

```text
isRunning
lastScheduledRunPath
lastScheduledRunAt
intervalSeconds
nextRunAt
remainingSeconds
displayText
menuDetailText
```

### 2. Keep the status item icon-only and put countdown in the dropdown

The status button will keep the Pi Learnings icon only. The dropdown menu will show:

```text
Cycle: running/waiting/not loaded
Next: 3:45 PM (1h57m04s)
Last scheduled: 11:45 AM
Interval: 4h
```

This avoids cluttering the macOS top bar while still making schedule state visible on click.

### 3. Poll every second for visible movement

The user wants to see the countdown moving while the dropdown is open, so the app refreshes schedule menu rows every second and registers the timer in common and event-tracking run loop modes. The status item remains icon-only and no notifications are emitted for countdown ticks.

### 4. Scheduled log beats newest run directory

Manual dry/live runs can be newer than the scheduled run. `cycle-stdout.log` is the schedule-specific source, so countdown uses that first. If no scheduled log exists, the monitor falls back to unknown rather than pretending a manual run establishes schedule.

## Risks / Trade-offs

- **LaunchAgent output format changes** → Use defensive parsing and show `--` instead of crashing.
- **Machine sleeps through a scheduled run** → Countdown may briefly show overdue/scheduling soon until LaunchAgent runs again; menu details should make this visible.
- **Status item becomes too wide** → Use compact text and keep menu details for full timestamps.
- **Manual runs confuse last-run state** → Only parse `cycle-stdout.log` for countdown.

## Migration Plan

1. Add `CycleScheduleMonitor.swift`.
2. Wire monitor timer into `AppDelegate`.
3. Update menu rows and README.
4. Build, install, restart app.
5. Verify LaunchAgent status still loads and menu bar title updates.
