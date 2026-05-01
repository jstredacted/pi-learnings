## 1. DGM Scaffold and Config

- [x] 1.1 Create `/Users/justin/.pi/agent/self-learning/dgm/` module structure with config, policy, motifs, cycle counter, replay, branch, archive, and stepping-stone directories.
- [x] 1.2 Port Bryan scaffold concepts into Pi-native TypeScript/Bun modules without hardcoded `/home/bryan` paths.
- [x] 1.3 Add DGM config flags for enabled stages, cost caps, replay caps, timeouts, exploration interval, mutation tiers, and dry-run defaults.
- [x] 1.4 Add shared JSON schemas/types for digest, friction event, replay scenario, replay result, branch snapshot, stepping stone, fitness report, and metaproductivity record.
- [x] 1.5 Add DGM status output to `latest.sh` so the operator can see current mode, branch, replay score, latest variant, and cost caps.

## 2. Session Digest and Friction Mining

- [x] 2.1 Implement `build-session-digest.ts` to scan bounded Pi sessions, correction memory, run ledgers, mutation ledgers, and Pi Learnings logs.
- [x] 2.2 Implement source caps by file count, bytes, time window, and max digest size.
- [x] 2.3 Implement `extract-friction.ts` to produce structured friction events from corrections, failed tool calls, repeated blockers, policy misses, and user interventions.
- [x] 2.4 Implement dedupe and motif assignment for friction events.
- [x] 2.5 Write digest and friction reports into DGM state and link them from run summaries.

## 3. Replay and Structural Eval Bank

- [x] 3.1 Seed replay scenarios for known Pi Learnings failures: notification signing, LaunchAgent missing Node, KeepAlive relaunch loop, socket false liveness, mutation ledger ambiguity, AutoDream stale target, theoretical scout candidates, and missing no-candidate auto-mutation decision.
- [x] 3.2 Implement `extract-replay-scenarios.ts` to convert eligible friction events into replay scenario JSON.
- [x] 3.3 Implement `run-replay-eval.ts` with live and dry-run modes, timeout handling, stdout/stderr capture, and pass/behavioral_fail/infra_fail/skipped classification.
- [x] 3.4 Implement `run-all-replays.ts` with replay caps, holdout support, motif grouping, summary scoring, and result persistence.
- [x] 3.5 Implement structural response checks for action-before-analysis, protected-operation-confirmation, overcomplication, and expected no-op behavior.
- [x] 3.6 Verify replay evals can run in dry mode without LLM cost and produce stable summaries.

## 4. Hybrid Evaluator and Anti-Goodhart Scoring

- [x] 4.1 Implement `evaluate-candidate.ts` to combine deterministic evals, keyword retention, replay, structural, novelty, and fitness scoring.
- [x] 4.2 Add infra-failure exclusion so provider/timeout/empty-output failures do not count as behavioral regressions.
- [x] 4.3 Add continuous replay scoring for partial good-pattern improvement and bad-pattern avoidance.
- [x] 4.4 Add configurable fitness delta threshold and recommended action output.
- [x] 4.5 Wire hybrid eval reports into existing `auto-mutate.ts` archives without breaking current deterministic evals.
- [x] 4.6 Add validation fixtures for pass, behavioral failure, infra failure, and non-regressing exploration cases.

## 5. Builder, Critic, and Candidate Package Expansion

- [x] 5.1 Extend candidate package schema with DGM mode, builder metadata, critic result, novelty score, risk tier, file operations, and rollback path.
- [x] 5.2 Split candidate flow into scout intent, builder patch generation, critic review, risk gate, snapshot, apply, eval, and finalizer stages.
- [x] 5.3 Add controlled file creation support for allowlisted DGM, prompt, skill, eval, and documentation directories.
- [x] 5.4 Add critic rejection paths for vague, duplicate, untestable, policy-blocked, or unsafe candidates.
- [x] 5.5 Verify existing low-risk auto-mutation fixtures still pass after the schema expansion.

## 6. Tiered Risk Gate and Mutation Scope

- [x] 6.1 Define Tier 0-4 mutation target policy in DGM config and risk-gate code.
- [x] 6.2 Allow Tier 0 state/eval artifacts and Tier 1 self-learning scripts/prompts/docs to auto-apply only when evals pass.
- [x] 6.3 Mark global prompts, skills, extension behavior, and Pi Learnings app behavior as Tier 2 manual-review by default.
- [x] 6.4 Keep LaunchAgents, provider config, shell profiles, memory-wiki rewrites, databases, credentials, auth, and destructive operations manual-only or blocked.
- [x] 6.5 Write tiered risk reports to candidate archives before apply, branch activation, or block.
- [x] 6.6 Add protected-path fixture tests for every Tier 3/Tier 4 class.

## 7. Exploit/Explore Cycle Orchestration

- [x] 7.1 Add cycle counter and mode selection: exploitation for five cycles, exploration every sixth cycle by default.
- [x] 7.2 Update `run-cycle.ts` to orchestrate digest, friction, mode select, scout, builder, critic, evaluator, finalizer, archive, and notification stages.
- [x] 7.3 Add stage ledger records for ran/skipped/failed/cost-capped states.
- [x] 7.4 Add exploration prompt/context using recent stepping stones, low-novelty streaks, and learned knowledge.
- [x] 7.5 Keep v1 fallback path available when DGM is disabled or a DGM preflight fails.
- [x] 7.6 Verify `run-cycle.ts --no-llm` exercises deterministic DGM stages and does not invoke GPT.

## 8. Branches, Promotion, and Rollback

- [x] 8.1 Implement `branch-manager.ts` commands for create, list, activate, snapshot, promote, diff, and prune.
- [x] 8.2 Store branch metadata, file snapshots, eval history, lineage, and active branch marker.
- [x] 8.3 Snapshot current live genome before branch activation and write rollback package.
- [x] 8.4 Add promotion rules based on required eval pass and configured fitness threshold.
- [x] 8.5 Add branch decision archives and ledger entries.
- [x] 8.6 Verify branch activation and rollback against temporary fixture files before enabling live genome targets.

## 9. Stepping Stones and Metaproductivity

- [x] 9.1 Implement `save-stepping-stone.ts` for discarded, rolled-back, and non-promoted variants.
- [x] 9.2 Store hypothesis, changed files, diffs, eval results, discard reason, and potential future value.
- [x] 9.3 Add retention policy for stale or excessive stepping stones.
- [x] 9.4 Implement `track-metaproductivity.ts` to record direct eval deltas, descendant references, novelty, and enabled future mutations.
- [x] 9.5 Feed recent stepping stones and high-CMP areas into scout/builder context as advisory input.
- [x] 9.6 Verify kept and discarded fixture mutations update stepping-stone and CMP ledgers correctly.

## 10. Learned Knowledge Integration

- [x] 10.1 Create Pi-native learned-knowledge directory, index schema, and markdown entry format.
- [x] 10.2 Implement manual source ingestion for text and local files first, with URL ingestion deferred or explicitly cost-aware.
- [x] 10.3 Distill sources into 5-15 actionable principles with title, source, tags, absorbed date, and principle count.
- [x] 10.4 Add bounded learned-knowledge lookup for scout/builder context.
- [x] 10.5 Ensure learned knowledge is advisory and never overrides AGENTS.md or risk gates.

## 11. Pi Learnings App and Operator Visibility

- [x] 11.1 Extend event models for DGM stage, replay failure, branch promotion, exploration summary, stepping-stone save, and metaproductivity milestone events.
- [x] 11.2 Add menu items for latest DGM run, latest replay summary, latest mutation, and latest branch status.
- [x] 11.3 Route DGM notifications to Ghostty summaries with archive paths.
- [x] 11.4 Preserve quiet/no-sound behavior for routine healthy no-op cycles.
- [x] 11.5 Rebuild, sign, install, and verify Pi Learnings.app after model/menu changes.

## 12. Verification and Rollout

- [x] 12.1 Run OpenSpec validation for `port-dgm-full-organism`.
- [x] 12.2 Run TypeScript/Bun checks for DGM modules.
- [x] 12.3 Run deterministic fixture suite for risk gate, replay evals, branch activation, rollback, stepping stones, and metaproductivity.
- [x] 12.4 Run `run-cycle.ts --no-llm` and confirm DGM deterministic stages succeed.
- [x] 12.5 Run one manual live DGM scout with strict cost caps and no auto-apply beyond Tier 0/Tier 1.
- [x] 12.6 Confirm LaunchAgent remains loaded and does not run concurrent DGM cycles.
- [x] 12.7 Confirm Pi Learnings notifications and Ghostty click-through work for DGM events.
- [x] 12.8 Update README with full organism architecture, commands, safety tiers, cost caps, and rollback instructions.
- [x] 12.9 Commit the completed implementation after verification passes.
