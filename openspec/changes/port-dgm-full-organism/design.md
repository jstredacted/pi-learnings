## Context

Pi Learnings v1 is live and healthy: a macOS LaunchAgent runs a GPT 5.5 xhigh scout every 4h, deterministic probes collect evidence, low-risk candidates can auto-apply, evals run before keep, ledgers/archive persist decisions, and Pi Learnings.app notifies Justin. This proved the guarded runtime but not the full Bryan DGM organism.

Bryan's scaffold at `/Users/justin/Downloads/self learning/agent/self-improve/` defines the target organism: session digest, friction extraction, replay scenario generation, hybrid evals, branch genomes, stepping stones, novelty tracking, metaproductivity, and exploit/explore scheduling. It cannot be copied directly because paths, cron, runtime assumptions, and risk posture are Bryan-specific. The work is a Pi-native port layered on the existing v1 loop.

## Goals / Non-Goals

**Goals:**
- Port the DGM scaffold into `/Users/justin/.pi/agent/self-learning/dgm/` while keeping the current v1 cycle operational.
- Convert recent Pi sessions and correction memory into structured friction, motifs, and replay scenarios.
- Evaluate mutations against keyword, replay, structural, novelty, fitness, and anti-Goodhart checks.
- Add exploit/explore interleaving, branch snapshots, stepping stones, and metaproductivity tracking.
- Expand mutation scope safely to prompts, skills, eval harnesses, and self-learning scripts using explicit risk tiers.
- Keep Pi Learnings notifications as the operator awareness layer.

**Non-Goals:**
- No fully unbounded mutation of credentials, provider config, auth files, shell profiles, LaunchAgents, databases, memory-wiki content, or destructive operations.
- No direct copy of Bryan's hardcoded `/home/bryan` scaffold.
- No removal of the existing v1 4h LaunchAgent until the DGM runtime is validated.
- No automatic promotion of medium/high-risk genome changes.
- No hidden high-cost replay storms; all expensive paths must be capped and auditable.

## Decisions

### 1. Layer DGM under `self-learning/dgm/`, keep v1 as the scheduler shell

The existing `/Users/justin/.pi/agent/self-learning/run-cycle.ts` remains the entrypoint used by the 4h LaunchAgent. It will call DGM modules when enabled. New DGM files live under:

```text
/Users/justin/.pi/agent/self-learning/dgm/
  config.json
  policy.md
  discovered-motifs.json
  cycle-counter.txt
  build-session-digest.ts
  extract-friction.ts
  extract-replay-scenarios.ts
  run-replay-eval.ts
  run-all-replays.ts
  evaluate-candidate.ts
  finalize-cycle.ts
  novelty-tracker.ts
  track-metaproductivity.ts
  branch-manager.ts
  save-stepping-stone.ts
```

Alternative considered: replace `run-cycle.ts` with Bryan's `run-cron-cycle.sh`. Rejected because v1 already has working LaunchAgent environment fixes, notifications, ledgers, and guardrails.

### 2. Use TypeScript/Bun, not `.mjs` clones

Bryan's scripts are `.mjs`; this port should use TypeScript executed with Bun to match the Pi Learnings runtime and existing `run-cycle.ts` / `auto-mutate.ts` code.

Alternative considered: copy `.mjs` scripts and patch paths. Rejected because duplicated runtime patterns would make guardrails and typed schemas harder to enforce.

### 3. Treat the mutable genome as tiered, not all-or-nothing

The genome includes self-learning policy/prompts/evals plus selected Pi prompts/skills. Risk tiers determine auto-apply eligibility:

| Tier | Auto? | Examples |
|---|---|---|
| 0 | yes | DGM state, motifs, replay scenarios, reports |
| 1 | yes if eval passes | self-learning probes, prompts, eval harness, Pi Learnings docs |
| 2 | manual-review by default | global prompts, skills, extension behavior, app code |
| 3 | manual-only | LaunchAgents, provider config, shell profiles, memory-wiki rewrites |
| 4 | blocked without explicit confirmation | credentials, auth, destructive DB/file operations |

Alternative considered: copy Bryan's broad mutation target list. Rejected because Justin's live Pi is production personal infrastructure.

### 4. Build replay evals from both seeded and mined scenarios

Seed replay scenarios from known Pi Learnings failures first, then allow mining from recent sessions/corrections. Seeded scenarios provide immediate regression coverage; mined scenarios allow growth.

Initial seeded replay bank:
- notification bundle unsigned / `UNErrorDomain error 1`
- LaunchAgent missing `node` in PATH
- app LaunchAgent `KeepAlive=true` duplicate relaunch loop
- socket file exists but daemon is dead
- mutation ledger mtime ambiguity
- AutoDream fresh-but-stale-target unresolved
- healthy probes but scout invents theoretical candidates
- missing `auto-mutation-decision.json` expected for no-candidate runs

Alternative considered: rely only on mining. Rejected because mining needs calibration and the known failures are already high-value holdouts.

### 5. Split cycle roles but keep them as internal stages

The DGM cycle will expose distinct stages:

```text
digest → friction → mode select → scout → builder → critic → evaluator → finalizer → archive → notify
```

These can be separate functions/scripts, but the first implementation does not need persistent multi-agent chat sessions. Each stage writes JSON artifacts so future versions can replace a stage with a separate model call.

Alternative considered: spawn multiple live Pi agents immediately. Rejected due to cost, complexity, and unclear eval signal.

### 6. Fitness must classify infra failures separately

Replay evals can fail because of provider, timeout, empty output, or CLI errors. Those must be `infra_fail`, excluded from behavioral fitness, and notified separately if repeated. Behavioral failures must be scored continuously where possible.

Alternative considered: binary pass/fail. Rejected because it Goodharts easily and confuses infrastructure with behavior.

### 7. Exploration runs are capped and non-promoting by default

Every 6th cycle is exploration. Exploration can create new files or propose novel skills/evals, but production auto-promotion remains low-risk only. Exploration mutations that are non-regressing but higher-risk become branches/stepping stones/manual review, not silent production edits.

Alternative considered: let exploration auto-apply all non-regressing changes. Rejected because novel skills/prompts can change behavior broadly.

### 8. Branches snapshot file contents, not git branches

DGM branches are genome snapshots under state, independent of git. Git remains human-operated repo history. Branch activation restores selected mutable files with snapshots and ledgers.

Alternative considered: use git branches. Rejected because mutable genome files span `~/.pi/agent`, app repo, and state directories.

## Risks / Trade-offs

- **Cost growth from replay/builder/critic cycles** → Add per-cycle model call caps, replay limits, timeout caps, and dry-run defaults for new eval types.
- **Replay evals accidentally mutate live state** → Run replay prompts with `pi --no-session` where possible and use scenarios that require written response structure, not destructive tool execution.
- **Eval overfitting / Goodharting** → Maintain holdout scenarios, continuous scoring, infra-fail classification, novelty scoring, and manual review for eval-harness mutations.
- **Mutation scope creep** → Enforce tiered risk gate before apply and never auto-apply Tier 3/4 surfaces.
- **Branch activation corrupts live files** → Snapshot before activation, validate file hashes/modes, and require rollback package before restore.
- **Noisy friction mining** → Start with seeded scenarios and mark mined scenarios advisory until repeated or manually promoted.
- **Notification fatigue** → Notify only for kept/discarded/rollback/manual-review/exploration-summary/provider-error; keep routine pass/noop quiet.

## Migration Plan

1. Add DGM scaffold and config disabled-by-default under `self-learning/dgm/`.
2. Seed replay scenarios from known Pi Learnings failures.
3. Implement dry-run digest/friction/replay summary generation without touching mutation flow.
4. Wire hybrid evals into `auto-mutate.ts` as advisory, then required for DGM-targeted changes.
5. Add finalizer/archive/stepping-stone records and validate rollback.
6. Enable exploit/explore counter while keeping production auto-apply low-risk only.
7. Expand mutation tiers after replay and structural evals are passing.
8. Update Pi Learnings app notifications/menu for DGM artifacts.
9. Run manual cycles before allowing unattended DGM stages in the 4h LaunchAgent.

Rollback strategy: keep v1 `run-cycle.ts` path intact. If DGM fails, disable DGM config and continue the previous scout/probe/auto-apply-low-risk loop.

## Open Questions

- Should replay evals use live `pi --no-session -p` immediately, or first use deterministic dry response fixtures until costs are measured?
- Which global prompts/skills should be Tier 2 manual-review candidates first?
- Should learned-knowledge ingestion be manual-only initially, or can local file distillation be auto-suggested?
- How many replay scenarios should run in unattended 4h cycles versus manual full eval cycles?
