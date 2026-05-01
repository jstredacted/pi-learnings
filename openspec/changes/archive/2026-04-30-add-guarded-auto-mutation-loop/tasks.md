## 1. Configuration and mode

- [x] 1.1 Add `auto-apply-low-risk` mode to `~/.pi/agent/state/pi-learnings/config.json` while preserving `supervised-candidate` fallback.
- [x] 1.2 Add auto-mutation config for `maxMutationsPerCycle`, allowlisted paths, protected paths, rollback behavior, eval commands, and notification behavior.
- [x] 1.3 Add config validation that refuses auto-apply when allowlists or protected-path rules are missing.

## 2. Candidate patch generation

- [x] 2.1 Define candidate patch package schema under `~/.pi/agent/state/pi-learnings/candidates/<candidateId>/patch-package.json`.
- [x] 2.2 Add patch generation prompt that converts candidate intent into a unified diff or file-operation plan without applying it.
- [x] 2.3 Save generated patch, model metadata, target files, hypothesis, and eval plan in the candidate folder.
- [x] 2.4 Reject untestable, duplicate, or vague candidates before patch generation.

## 3. Risk gate and novelty control

- [x] 3.1 Implement path allowlist matching for Pi Learnings/self-learning files.
- [x] 3.2 Implement protected path and destructive-operation detection.
- [x] 3.3 Implement novelty gate using recent mutation ledger/archive entries.
- [x] 3.4 Write risk reports with allow/deny decision, matched rules, and reasons.
- [x] 3.5 Enforce max one auto-applied mutation per cycle.

## 4. Snapshot, apply, and rollback

- [x] 4.1 Implement snapshot creation for every target file before applying a patch.
- [x] 4.2 Implement rollback manifest for modified, created, and deleted files.
- [x] 4.3 Implement patch application for allowlisted patches only.
- [x] 4.4 Implement rollback execution when evals fail.
- [x] 4.5 Verify rollback restores modified files and removes newly created files in a fixture run.

## 5. Eval runner

- [x] 5.1 Implement eval selection based on changed path categories.
- [x] 5.2 Run `run-cycle.ts --no-llm` for self-learning runner/config changes.
- [x] 5.3 Run Swift release build for Pi Learnings Swift app changes.
- [x] 5.4 Run OpenSpec validation for OpenSpec artifact changes.
- [x] 5.5 Record eval command, exit code, stdout/stderr tail, duration, and pass/fail status.

## 6. Keep/discard archive

- [x] 6.1 Create archive folder structure under `~/.pi/agent/state/pi-learnings/archive/`.
- [x] 6.2 Write candidate, patch, snapshot, risk report, eval-before, eval-after, decision, and summary files for each processed candidate.
- [x] 6.3 Mark mutations kept only after successful apply and evals.
- [x] 6.4 Mark candidates discarded when risk gate blocks, patch generation fails, or evals fail.
- [x] 6.5 Append keep/discard/rollback decisions to `mutations.jsonl` and relevant ledgers.

## 7. Pi Learnings mutation notifications

- [x] 7.1 Add notification event kinds for candidate proposed, mutation applied, eval passed, eval failed, mutation kept, mutation discarded, rollback applied, and manual review required.
- [x] 7.2 Include run ID, candidate ID, archive path, decision, eval result, rollback availability, and summary path in notification payloads.
- [x] 7.3 Use Pi Learnings custom review/applied/failure sound classes for mutation notifications.
- [x] 7.4 Verify notification click opens the mutation archive or run summary in Ghostty.

## 8. End-to-end guarded auto-apply

- [x] 8.1 Run a dry candidate through patch generation, risk gate, snapshot, eval, archive, and notification without applying.
- [x] 8.2 Run a fixture low-risk mutation through auto-apply and verify keep decision.
- [x] 8.3 Run a fixture failing mutation and verify rollback/discard notification.
- [x] 8.4 Run a protected-path candidate and verify manual-review notification.
- [x] 8.5 Enable `auto-apply-low-risk` only after end-to-end fixture verification passes.

## 9. Scheduling readiness

- [x] 9.1 Confirm recurring GPT 5.5 xhigh + patch-generation cost is acceptable before loading the 4h LaunchAgent.
- [x] 9.2 Install/load the 4h cycle LaunchAgent only after auto-apply guardrails pass.
- [x] 9.3 Run one scheduled kickstart and verify archive, ledger, notification, and no runaway loop.
