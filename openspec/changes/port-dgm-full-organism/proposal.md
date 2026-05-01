## Why

Pi Learnings v1 proved the safe supervised loop: scheduled GPT scout, guarded low-risk mutation, eval, archive, rollback, and native notification. The next step is to port Bryan's DGM-style self-improve scaffold into Pi-native form so the system becomes a full self-learning organism instead of a health-check-plus-patch loop.

## What Changes

- Add session digest and friction extraction so recent Pi sessions, corrections, failed tool usage, and repeated intervention patterns become structured improvement evidence.
- Add replay-based and structural behavioral evals seeded from real Pi Learnings failures and generated from session friction.
- Expand the cycle from single scout to DGM roles: digest/friction, scout, builder, critic, evaluator, finalizer, archive, notifier.
- Add exploitation/exploration scheduling: five targeted improvement cycles followed by one creative exploration cycle.
- Add genome branches for safe divergent experiments, promotion, rollback, and future crossover.
- Add stepping-stone archive for discarded and non-promoted variants so future exploration can reuse failed-but-interesting ideas.
- Add metaproductivity tracking so mutations are scored not only by immediate eval deltas but by whether they enable future improvements.
- Expand mutation scope from narrow Pi Learnings files to tiered, guarded mutation of prompts, skills, eval harnesses, and self-learning scripts.
- Preserve Pi Learnings v1 guardrails: max one production mutation per cycle, no credentials/auth/provider/destructive/database/memory-wiki edits without manual approval, snapshots before mutation, eval before keep, rollback on failure, and native notifications.
- Add a Pi-native learned-knowledge library integration modeled after Bryan's `/learn` flow.

## Capabilities

### New Capabilities
- `session-friction-mining`: Build recent-session digests, extract friction events, and convert recurring failures into candidate motifs and replay scenarios.
- `replay-behavioral-evals`: Run behavioral replay scenarios and structural response checks against the live Pi agent and score pass/fail/infra-fail outcomes.
- `dgm-genome-branches`: Maintain mutable genome branches, snapshots, eval history, activation, promotion, and future crossover material.
- `stepping-stone-archive`: Preserve discarded, failed, and non-promoted variants with hypotheses, diffs, eval results, and future-value notes.
- `metaproductivity-tracking`: Track direct impact, descendant impact, novelty, and mutation enablement across cycles.
- `learned-knowledge-library`: Distill curated user-provided URLs, files, or text into indexed markdown principles that can inform future cycles.

### Modified Capabilities
- `self-learning-scout-cycle`: Change from a single scout pass to a full DGM-style orchestration cycle with digest, friction, exploit/explore mode, role separation, and finalization.
- `candidate-patch-generation`: Extend candidate generation to builder/critic patch packages, optional new file creation, and explicit evaluator/self-learning-harness mutation.
- `eval-runner`: Add hybrid evals with replay, structural, keyword retention, novelty, anti-Goodhart scoring, and infrastructure-failure classification.
- `keep-discard-archive`: Upgrade archives to full variant records for kept, discarded, rolled-back, and stepping-stone outcomes.
- `mutation-risk-gating`: Add tiered mutation scopes for prompts, skills, eval harnesses, self-learning scripts, and manual-only protected surfaces.
- `novelty-repeat-control`: Replace simple repeat suppression with novelty tracking, low-novelty streak detection, and exploration recommendations.
- `auto-apply-low-risk`: Restrict auto-apply to safe DGM tiers while allowing broader manual-review proposals for higher-risk genome changes.
- `mutation-notifications`: Add notification states for replay failures, exploration cycles, branch promotions, stepping-stone saves, and metaproductivity milestones.

## Impact

- Affected runtime: `/Users/justin/.pi/agent/self-learning/**`
- Affected state: `/Users/justin/.pi/agent/state/pi-learnings/**`
- Affected app: `/Users/justin/Repositories/Personal/pi-learnings/Sources/PiLearnings/**`
- Affected docs/specs: `README.md`, `openspec/specs/**`
- Source reference: `/Users/justin/Downloads/self learning/agent/self-improve/**`
- Cost impact: full organism cycles may use more GPT 5.5 xhigh calls than v1 because replay, builder, critic, and exploration paths can invoke additional model runs. The implementation must include cost caps and default conservative scheduling.
- Safety impact: mutation scope expands, but production auto-apply remains low-risk and allowlisted only. Higher-risk prompt, skill, extension, LaunchAgent, auth, provider, database, shell, and memory-wiki changes remain manual-review or blocked.
