## Context

Pi already has native status notifications, session files, extensions, pi-mem, AutoDream state, and Ghostty as Justin's terminal runtime. Bryan's self-improvement scaffold proves a guarded mutation loop can work, but Justin wants a supervised version: the LLM should run regularly, notice non-obvious patterns, and propose candidates, while application remains approval-gated.

Herdr was evaluated and removed from the plan. Ghostty is the runtime and notification click-through target.

## Goals / Non-Goals

**Goals:**

- Run a real GPT 5.5 xhigh scout cycle every 4h once scheduled.
- Keep deterministic probes as evidence, not as the whole intelligence layer.
- Create a separate Pi Learnings macOS app, bundle ID, icon, socket, and logs.
- Route notification clicks to Ghostty-native run summaries or Pi session resume commands.
- Store every run, learning, candidate, notification, and future mutation in append-only JSONL ledgers.
- Allow candidate creation, but require Justin approval before live mutation.

**Non-Goals:**

- No Herdr integration.
- No Bryan-style blind auto-keep on eval pass.
- No credential, auth, shell profile, or destructive mutation.
- No LaunchAgent activation without explicit operator action because it triggers recurring LLM cost.

## Decisions

### Separate app instead of reusing Pi Notifications

Pi Learnings is a separate Swift app copied from Pi Notifications and renamed. It uses `com.justin.pi-learnings`, `/tmp/pi-learnings.sock`, and `~/.pi/agent/state/pi-learnings`. This keeps self-learning decision notifications out of the existing Pi Notifications app and gives macOS a separate Notification Center identity.

Alternative considered: add a new channel to Pi Notifications. Rejected because it pollutes the existing status-notification mental model and macOS notification settings.

### Ghostty-native click-through

Learning events carry `summaryPath`, optional `sessionFile`, and `openCommand`. Clicking a notification runs the open command or falls back to opening Ghostty with a run summary. This keeps the path simple now that Herdr is removed.

Alternative considered: use Accessibility tab routing. Rejected for v1 because run-specific Ghostty windows with explicit commands are more deterministic.

### LLM scout every 4h, not just health checks

The cycle collects deterministic evidence, then GPT 5.5 xhigh reviews it for suspicious degradation, repeated friction, and learning opportunities. Fixed probes are sensors; the LLM scout is the pattern recognizer.

Alternative considered: deterministic health-check-only watchdog. Rejected because it cannot find unknown unknowns or propose better probes/evals.

### Supervised candidate mode

The scout may create a candidate proposal folder, but the system does not apply patches to live Pi. Candidate packages contain hypothesis, proposed change, files likely affected, eval plan, and risk. Future phases can add patch generation and eval execution, still gated by approval.

Alternative considered: Bryan-style auto-apply if evals pass. Rejected until Justin has enough observed evidence to trust the guardrails.

### LaunchAgent exists but is not installed automatically

The repo/state includes a 4h LaunchAgent plist and installer script. Installation is explicit because it creates recurring GPT 5.5 xhigh usage.

## Risks / Trade-offs

- Recurring LLM cost → LaunchAgent is not loaded automatically; manual install is required.
- Notification spoofing over local socket → socket is local and chmod `0600`; events are also logged to JSONL.
- Scout returns invalid JSON → run is preserved as `provider_error` with raw output for inspection.
- Ghostty open command quoting fails → summary paths remain in the ledger and can be opened manually.
- Candidate proposals are too shallow initially → v1 stores candidate intent first; patch/eval automation can be added after trust is established.

## Migration Plan

1. Build `Pi Learnings.app` from `/Users/justin/Repositories/Personal/pi-learnings`.
2. Launch the app manually and grant notification permission.
3. Run `~/.pi/agent/self-learning/run-cycle.ts --test-notification` to verify the app receives events.
4. Run `~/.pi/agent/self-learning/run-cycle.ts --no-llm` to verify evidence and ledgers without cost.
5. Run one manual real GPT 5.5 xhigh cycle.
6. Only after approval, install the 4h LaunchAgent using `install-cycle-launchagent.sh`.

Rollback is simple: quit Pi Learnings, remove/unload `com.justin.pi-learnings.cycle`, and leave the JSONL ledgers intact for audit.

## Open Questions

- Whether future candidate patch generation should happen in an isolated clone/worktree or a temporary copy of `~/.pi/agent`.
- Which eval suite should be considered sufficient for first low-risk auto-apply experiments.
- Whether notification approval should become a native app action or remain Ghostty/Pi command driven.
