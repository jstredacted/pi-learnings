## Why

Pi Learnings has proven the awareness/scout loop: GPT 5.5 xhigh can find useful improvements, structured probes can verify them, and notifications keep Justin informed. The next step is to remove the manual bottleneck by adding Bryan-style guarded auto-mutation for low-risk improvements while preserving Pi Learnings notifications and auditability.

## What Changes

- Add an `auto-apply-low-risk` mode for safe, allowlisted self-learning mutations.
- Add candidate patch generation that converts scout candidates into concrete patch packages.
- Add risk gating with allowlists, denylists, mutation limits, and protected paths.
- Add snapshots and rollback manifests before any applied mutation.
- Add an eval runner that verifies mutations before keep/discard decisions.
- Add keep/discard archive records per cycle, modeled after Bryan's guarded loop.
- Add novelty and repeat-control checks so the agent can keep improving without looping on duplicate theoretical probes.
- Add Pi Learnings notifications for candidate proposed, mutation applied, eval passed, eval failed, rollback, discard, and cycle failure.
- Keep full manual approval for credentials, auth/provider config, shell profiles, LaunchAgents, database writes, memory-wiki content rewrites, destructive commands, and any non-allowlisted path.

## Capabilities

### New Capabilities

- `candidate-patch-generation`: Generate concrete candidate patch packages from scout findings.
- `mutation-risk-gating`: Classify candidate risk and enforce allowlist/denylist policy before application.
- `snapshot-and-rollback`: Snapshot target files before mutation and restore them on failed eval or rollback.
- `eval-runner`: Run deterministic evals for Pi Learnings/self-learning changes before keep/discard.
- `keep-discard-archive`: Archive candidate evidence, diffs, evals, and decisions chronologically.
- `auto-apply-low-risk`: Automatically apply only low-risk, allowlisted, testable improvements.
- `mutation-notifications`: Notify Justin through Pi Learnings for every important auto-mutation stage.
- `novelty-repeat-control`: Prevent duplicate or untestable mutation loops while allowing novel improvements.

### Modified Capabilities

None.

## Impact

- Live Pi self-learning runner: `/Users/justin/.pi/agent/self-learning/run-cycle.ts` and new helper modules/scripts under `/Users/justin/.pi/agent/self-learning/`.
- Pi Learnings state: `/Users/justin/.pi/agent/state/pi-learnings/` including candidates, archive, snapshots, eval results, and mutation ledgers.
- Pi Learnings app/repo: `/Users/justin/Repositories/Personal/pi-learnings` for notification behavior and docs.
- Optional scheduled behavior: existing 4h LaunchAgent will run auto-apply-low-risk once enabled.
- Cost impact: every scheduled cycle uses GPT 5.5 xhigh; patch generation may add one additional model call when a candidate is actionable.
