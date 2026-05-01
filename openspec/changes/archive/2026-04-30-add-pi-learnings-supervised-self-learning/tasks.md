## 1. Pi Learnings app

- [x] 1.1 Create `/Users/justin/Repositories/Personal/pi-learnings` from Pi Notifications as a separate local Personal repo.
- [x] 1.2 Rename Swift package, executable, app display name, bundle ID, logs, and LaunchAgent identity to Pi Learnings.
- [x] 1.3 Use `/Users/justin/Downloads/PiLearning.png` as the app icon and generate `AppIcon.icns`.
- [x] 1.4 Replace Pi status event handling with Pi Learnings event handling on `/tmp/pi-learnings.sock`.
- [x] 1.5 Build `Pi Learnings.app` successfully.

## 2. Ghostty runtime

- [x] 2.1 Add notification route metadata for `runId`, `candidateId`, `summaryPath`, `sessionFile`, and `openCommand`.
- [x] 2.2 Implement Ghostty-native click-through with summary/session fallback.
- [x] 2.3 Remove Herdr from the runtime plan and specs.

## 3. Self-learning cycle

- [x] 3.1 Create `~/.pi/agent/state/pi-learnings/config.json` with supervised-candidate mode and GPT 5.5 xhigh config.
- [x] 3.2 Create `~/.pi/agent/self-learning/run-cycle.ts` using Bun.
- [x] 3.3 Collect deterministic evidence into per-run folders.
- [x] 3.4 Add dry-run and test-notification modes that avoid GPT 5.5 cost.
- [x] 3.5 Add GPT 5.5 xhigh scout invocation for real runs.

## 4. Ledgers and candidates

- [x] 4.1 Create state directories for runs, candidates, logs, and ledgers.
- [x] 4.2 Append run records to `runs.jsonl`.
- [x] 4.3 Append learning records to `learnings.jsonl` when the scout finds signal.
- [x] 4.4 Append notification records to `notifications.jsonl` even if the app socket is unavailable.
- [x] 4.5 Create candidate proposal folders when the scout returns a candidate.
- [x] 4.6 Add applied mutation approval commands and write applied changes to `mutations.jsonl`.

## 5. Scheduling

- [x] 5.1 Create a LaunchAgent plist for a 4h cycle.
- [x] 5.2 Create an installer script for the LaunchAgent.
- [x] 5.3 Install/load the LaunchAgent only after Justin explicitly confirms recurring GPT 5.5 xhigh cost.

## 6. Verification

- [x] 6.1 Validate Swift release build.
- [x] 6.2 Run `run-cycle.ts --test-notification` without LLM cost.
- [x] 6.3 Run `run-cycle.ts --no-llm` without LLM cost.
- [x] 6.4 Launch Pi Learnings.app, grant notification permission, and confirm native banner delivery.
- [x] 6.5 Run one real GPT 5.5 xhigh scout manually.
- [x] 6.6 Validate notification click opens the run summary in Ghostty.
