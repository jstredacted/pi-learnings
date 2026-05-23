# Pi Learnings

Native macOS notifications for Justin's supervised Pi self-learning loop.

Pi Learnings is intentionally separate from Pi Notifications. Pi Notifications is for normal Pi session status. Pi Learnings is for decisions from the self-learning scout: detected patterns, candidate mutations, eval outcomes, approval-needed changes, and provider/cycle failures.

## App identity

```text
App name: Pi Learnings
Bundle ID: com.justin.pi-learnings
Socket: /tmp/pi-learnings.sock
State: ~/.pi/agent/state/pi-learnings
Icon source: /Users/justin/Downloads/PiLearning.png
```

## Build

```bash
./scripts/build-app.sh
./scripts/install-app.sh
open "/Users/justin/Applications/Pi Learnings.app"
```

The installer copies and ad-hoc signs the built bundle at:

```text
/Users/justin/Applications/Pi Learnings.app
```

Signing matters because macOS UserNotifications must see the bundle ID `com.justin.pi-learnings`, not the raw Swift executable identity. Opening the app will request macOS notification permission and auto-install its login LaunchAgent, matching the Pi Notifications helper behavior.

The macOS status item stays icon-only. The dropdown menu shows the 4h cycle state: `RUN` while `com.justin.pi-learnings.cycle` is active, otherwise the next scheduled time plus a seconds-level countdown such as `Next: 3:45 PM (1h57m04s)`. The menu updates every second while the app is running. The countdown is derived from the cycle LaunchAgent and `~/.pi/agent/state/pi-learnings/logs/cycle-stdout.log`, not manual run folders.

The menu includes schedule details plus **Open Latest Learning**, **Open Latest DGM Run**, **Open Latest Replay Summary**, **Open Latest Mutation**, and **Open Branch Status** for Ghostty-native review.

## Self-learning cycle

Live cycle files live outside this repo under Pi's agent state:

```text
~/.pi/agent/self-learning/run-cycle.ts
~/.pi/agent/self-learning/com.justin.pi-learnings.cycle.plist
~/.pi/agent/self-learning/install-cycle-launchagent.sh
~/.pi/agent/state/pi-learnings/config.json
```

Manual safe tests:

```bash
~/.pi/agent/self-learning/run-cycle.ts --test-notification
~/.pi/agent/self-learning/run-cycle.ts --no-llm
~/.pi/agent/self-learning/run-cycle.ts --autodream-review-fixture persisted
~/.pi/agent/self-learning/run-cycle.ts --autodream-review-fixture repeat
```

Real scout run, uses GPT 5.5 xhigh:

```bash
~/.pi/agent/self-learning/run-cycle.ts
```

Install the 4h LaunchAgent only after accepting recurring GPT 5.5 xhigh cost:

```bash
~/.pi/agent/self-learning/install-cycle-launchagent.sh
```

## Full organism mode

Current mode is `auto-apply-low-risk` with a DGM organism layer:

```text
sessions → digest → friction mining → replay scenarios → scout → builder → critic → evaluator → finalizer → branch/keep/discard/rollback → stepping stones → metaproductivity → notification
```

DGM runtime paths:

```text
~/.pi/agent/self-learning/dgm/
~/.pi/agent/state/pi-learnings/dgm/
```

Key commands:

```bash
~/.pi/agent/self-learning/latest.sh
~/.pi/agent/self-learning/run-cycle.ts --no-llm
cd ~/.pi/agent/self-learning/dgm && bun run-all-replays.ts
cd ~/.pi/agent/self-learning/dgm && bun branch-manager.ts list
```

Safety tiers:

| Tier | Auto? | Scope |
|---|---|---|
| Tier 0 | yes | DGM state/eval artifacts |
| Tier 1 | yes if evals pass | self-learning scripts, prompts, evals, docs |
| Tier 2 | manual-review default | global prompts, skills, extension behavior, app code |
| Tier 3 | manual only | LaunchAgents, provider config, shell profiles, memory-wiki rewrites |
| Tier 4 | blocked without explicit confirmation | credentials, auth, destructive operations, databases, secrets |

Cost caps are configured in `~/.pi/agent/self-learning/dgm/config.json`. Live replay evals are disabled by default; dry replay fixtures run without LLM cost. Rollback uses per-candidate snapshots plus DGM branch snapshots.

## Sound policy

```text
test                         -> macOS Pop
learningDetected             -> macOS Tink
candidateCreated             -> native-ish custom review-needed.aiff from https://youtu.be/B6oFFwAAmPc
approvalRequired             -> native-ish custom review-needed.aiff from https://youtu.be/B6oFFwAAmPc
evalPassed                   -> native-ish custom review-needed.aiff from https://youtu.be/B6oFFwAAmPc
branchPromotion, explorationSummary, metaproductivityMilestone -> review-needed.aiff
providerError, cycleTimeout, replayInfraFailure -> native-ish custom system-unhealthy.aiff from https://youtu.be/NywHM7bXIpU
evalFailed, scoutNoop, dgmStage, steppingStoneSaved -> no sound
```

## Ledgers

```text
~/.pi/agent/state/pi-learnings/runs.jsonl
~/.pi/agent/state/pi-learnings/learnings.jsonl
~/.pi/agent/state/pi-learnings/candidates.jsonl
~/.pi/agent/state/pi-learnings/mutations.jsonl
~/.pi/agent/state/pi-learnings/supervised-queue.jsonl
~/.pi/agent/state/pi-learnings/notifications.jsonl
```

Persistent AutoDream open targets are routed to `supervised-queue.jsonl` as `manual-review` records with `approvalRequired=true`; the cycle only points to inspection/consolidation commands and does not run AutoDream consolidation automatically.

`mutations.jsonl` is reserved for approved/applied changes; proposed candidates are not applied mutations.
