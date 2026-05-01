## Context

Pi Learnings currently provides a native notification layer, GPT 5.5 xhigh scout, structured health probes, mutation ledgers, and manual supervised mutation records. The loop has already found and fixed real issues: AutoDream source validation, stale memory-wiki consolidation, LaunchAgent thrash, mutation-ledger ambiguity, and daemon liveness. However, every mutation was still applied manually.

The target is Bryan-style guarded self-improvement with Justin's Pi Learnings awareness layer: the agent may auto-apply low-risk, allowlisted improvements, run evals, keep/discard, rollback on failure, and notify Justin with what changed and why.

## Goals / Non-Goals

**Goals:**

- Enable `auto-apply-low-risk` mode for safe self-learning changes.
- Generate concrete patch packages from scout candidates.
- Enforce risk gates before any file write.
- Snapshot files before mutation and support rollback.
- Run deterministic evals before keep/discard decisions.
- Archive every candidate and decision in a Bryan-style chronological record.
- Notify Pi Learnings for proposed, applied, kept, discarded, failed, and rolled-back mutations.
- Preserve novelty and exploration so the agent keeps improving, while blocking duplicate/untestable loops.

**Non-Goals:**

- No broad autonomous mutation across all Pi or system files.
- No automatic credential/auth/provider/shell/LaunchAgent/database/destructive changes.
- No silent mutation without ledger and notification.
- No replacing Bryan's full replay suite in one step; v1 starts with deterministic evals and expands.
- No Herdr integration.

## Decisions

### Use guarded auto-apply instead of full auto-mutation

The mode becomes `auto-apply-low-risk`, not unrestricted auto-apply. The executor may apply only low-risk, allowlisted, testable changes. Anything outside policy becomes manual-review with a notification.

Alternative: full Bryan-style auto-apply for everything that passes evals. Rejected because Justin wants awareness and because local guardrails/evals are still immature.

### Split scout and patch generation

The scout identifies learning opportunities and candidate intent. A separate patch-generation step turns an actionable candidate into a patch package. This keeps the scout from mixing diagnosis with file edits and makes risk gating easier.

Alternative: let the scout directly edit files. Rejected because it blurs candidate/eval/apply boundaries.

### Apply patches only after risk gate

The risk gate checks candidate risk, path allowlists, forbidden patterns, mutation count, and destructive-command indicators before snapshot/apply. The initial auto-apply allowlist is limited to Pi Learnings/self-learning code and config.

Allowed initial paths:

```text
/Users/justin/.pi/agent/self-learning/**
/Users/justin/.pi/agent/state/pi-learnings/config.json
/Users/justin/Repositories/Personal/pi-learnings/Sources/PiLearnings/**
/Users/justin/Repositories/Personal/pi-learnings/scripts/**
/Users/justin/Repositories/Personal/pi-learnings/README.md
```

Manual-only paths and actions:

```text
/Users/justin/.pi/agent/auth.json
provider/model credential config
shell profiles
LaunchAgents
Supabase/database writes
memory-wiki content rewrites
destructive filesystem operations
```

### Snapshot before mutation

Before applying a patch, the executor copies every target file to a run-local snapshot directory and writes a rollback manifest. Rollback restores the snapshot if evals fail.

### Deterministic evals first

Initial evals are deterministic and cheap:

```bash
/Users/justin/.pi/agent/self-learning/run-cycle.ts --no-llm
swift build -c release
openspec validate <change> --type change --json
```

The eval runner selects only relevant evals based on changed paths. Replays/holdouts can be added later.

### Keep/discard archive as source of truth

Every candidate gets an archive record:

```text
~/.pi/agent/state/pi-learnings/archive/<timestamp>_<decision>/
  candidate.json
  patch.diff
  snapshot/
  eval-before.json
  eval-after.json
  decision.json
  summary.md
```

This mirrors Bryan's archive mental model while keeping Pi Learnings-specific notification metadata.

### Notify after every important stage

Pi Learnings remains the awareness layer. Notifications fire for candidate proposed, mutation applied, eval passed/kept, eval failed/discarded, rollback applied, manual review required, and cycle/provider failure.

### Keep novelty, remove duplicate loops

The scout may propose novel improvements even when health is green. The novelty gate blocks duplicate, untestable, or purely theoretical candidates, but does not force `scout_noop` just because current probes are healthy.

## Risks / Trade-offs

- Auto-apply can break live Pi → restrict to allowlisted low-risk files, snapshot before apply, eval after apply, rollback on failure.
- GPT patch generation can produce invalid patches → apply in a patch package step and validate before writing.
- Eval suite can be too weak → start with deterministic evals and archive misses as new eval candidates.
- Notification fatigue → notify all applied/failed/manual-review mutations, but do not notify `scout_noop` by default.
- Cost increases → patch generation adds model calls only for actionable candidates; max one mutation per cycle.
- Infinite probe loop → novelty gate blocks duplicates/untestable ideas while allowing genuine new improvements.

## Migration Plan

1. Keep current `supervised-candidate` mode as fallback.
2. Add config fields for `auto-apply-low-risk`, allowlists, denylists, max mutations, evals, snapshots, and notifications.
3. Implement patch package generation in dry-run/manual mode first.
4. Implement risk gate and verify it rejects protected paths.
5. Implement snapshot/apply/rollback around allowlisted fixture changes.
6. Implement eval runner and keep/discard archive.
7. Enable `auto-apply-low-risk` for allowlisted Pi Learnings/self-learning paths.
8. Run one manual cycle, inspect notification/archives, then enable 4h LaunchAgent.

Rollback: set mode back to `supervised-candidate`, disable auto-apply in config, and use archive rollback manifests for any failed mutation.

## Open Questions

- Whether patch generation should use unified diffs only or JSON file-operation plans.
- Whether Swift app changes should auto-rebuild/reinstall or stop at repo patch + notification.
- When to add replay/holdout evals comparable to Bryan's scaffold.
- Whether approval can be given through Pi Learnings UI later, instead of Ghostty/Pi commands.
