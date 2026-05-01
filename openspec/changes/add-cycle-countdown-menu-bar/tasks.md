## 1. Schedule Monitor

- [x] 1.1 Add `CycleScheduleMonitor.swift` with LaunchAgent state parsing, scheduled stdout parsing, interval detection, next-run calculation, and compact display formatting.
- [x] 1.2 Handle unknown, overdue, countdown, and running states defensively.
- [x] 1.3 Ensure manual run folders are not used as schedule truth.

## 2. Menu Bar Integration

- [x] 2.1 Wire a 30-second timer in `AppDelegate` to refresh cycle schedule state.
- [x] 2.2 Update status item button to show icon plus countdown/running text.
- [x] 2.3 Add menu rows for cycle status, next run, last scheduled run, and interval.
- [x] 2.4 Preserve existing severity icon and learning tooltip behavior.

## 3. Docs and Verification

- [x] 3.1 Update README with countdown behavior and schedule source.
- [x] 3.2 Validate OpenSpec change.
- [x] 3.3 Run Swift release build.
- [x] 3.4 Build, install, sign, restart Pi Learnings.app.
- [x] 3.5 Verify app process is running and LaunchAgent schedule is readable.
- [x] 3.6 Commit the implementation.
