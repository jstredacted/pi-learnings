## Why

Pi Learnings now runs a live 4h self-learning organism, but the menu bar only shows learning severity and requires opening summaries to know when the next scheduled cycle will run. A compact countdown and running indicator gives Justin ambient awareness without checking logs or waiting for notifications.

## What Changes

- Add a dropdown-menu countdown showing time until the next scheduled Pi Learnings cycle.
- Show an explicit running state in the dropdown while `com.justin.pi-learnings.cycle` is active.
- Derive schedule state from the LaunchAgent and scheduled cycle stdout log, not manual run folders.
- Add menu detail rows for cycle status, next run with remaining countdown, last scheduled run, and LaunchAgent interval.
- Keep the macOS status item icon-only and avoid noisy notifications.

## Capabilities

### New Capabilities
- `cycle-countdown-menu-bar`: Menu bar and menu status display for the recurring Pi Learnings 4h LaunchAgent cycle.

### Modified Capabilities
- `pi-learnings-notifications`: Extend the Pi Learnings app surface to include ambient schedule state in the status item and menu.

## Impact

- Affected app code: `Sources/PiLearnings/AppDelegate.swift`, new schedule status helper under `Sources/PiLearnings/`.
- Affected docs: `README.md`.
- Affected OpenSpec: new change specs for countdown/status behavior.
- No change to the 4h LaunchAgent itself, model usage, auto-mutation policy, or notification delivery.
