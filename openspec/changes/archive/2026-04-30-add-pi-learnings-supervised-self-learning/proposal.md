## Why

Justin wants a self-learning Pi layer that actually thinks every four hours, notices unknown degradation and repeated friction, and proposes durable improvements without silently changing live Pi. The first version must build trust: GPT 5.5 xhigh can scout, propose candidates, and explain what it learned, but Justin keeps approval control.

## What Changes

- Add a separate native macOS notification app, **Pi Learnings**, with its own bundle ID, icon, socket, logs, and Notification Center identity.
- Add a Ghostty-native click target so learning notifications open the relevant run summary or resumable Pi session without Herdr.
- Add a supervised 4h self-learning scout cycle using `openai-codex/gpt-5.5` with `xhigh` thinking.
- Add deterministic evidence collection as input to the LLM scout, without reducing the system to only fixed health checks.
- Add candidate packages for proposed probes/evals/skills/config changes, with no live mutation until Justin approves.
- Add JSONL ledgers for runs, learnings, candidates, mutations, notifications, and debug logs.
- Add a launchd plist and installer script for the 4h cycle, but keep installation as an explicit operator action because it can incur recurring LLM cost.

## Capabilities

### New Capabilities

- `pi-learnings-notifications`: Separate Pi Learnings notification app and local event protocol.
- `ghostty-learning-runtime`: Ghostty-native open/resume behavior for notification click-through.
- `self-learning-scout-cycle`: Scheduled GPT 5.5 xhigh scout that reviews evidence and identifies learning opportunities.
- `candidate-mutation-review`: Candidate package and approval-required mutation workflow.
- `pi-config-health-probes`: Deterministic evidence probes that feed the scout and can evolve over time.

### Modified Capabilities

None.

## Impact

- New repo/app: `/Users/justin/Repositories/Personal/pi-learnings`.
- Live Pi state/config paths under `/Users/justin/.pi/agent/state/pi-learnings` and `/Users/justin/.pi/agent/self-learning`.
- macOS app bundle: `Pi Learnings.app`, bundle ID `com.justin.pi-learnings`.
- Local socket: `/tmp/pi-learnings.sock`.
- Optional LaunchAgent: `com.justin.pi-learnings.cycle` running every 14,400 seconds.
- Recurring GPT 5.5 xhigh usage once the LaunchAgent is installed or the cycle is run manually without `--no-llm`.
