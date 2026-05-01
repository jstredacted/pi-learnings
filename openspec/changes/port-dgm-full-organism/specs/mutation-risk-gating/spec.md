## MODIFIED Requirements

### Requirement: Risk gate before apply
The system SHALL run a tiered risk gate before applying any candidate patch, branch activation, or DGM genome mutation.

#### Scenario: Low-risk allowlisted patch
- **WHEN** a patch is low-risk, testable, and only targets Tier 0 or Tier 1 allowlisted paths
- **THEN** the risk gate SHALL allow it to proceed to snapshot and apply.

#### Scenario: Protected path patch
- **WHEN** a patch targets credentials, auth config, shell profiles, provider config, LaunchAgents, database writes, memory-wiki content rewrites, destructive operations, or other Tier 3/Tier 4 surfaces
- **THEN** the risk gate SHALL block auto-apply and SHALL mark the candidate manual-review or forbidden according to policy.

### Requirement: Max one auto-mutation per cycle
The system SHALL apply at most one automatic production mutation per scout cycle.

#### Scenario: Multiple candidates are generated
- **WHEN** more than one candidate is actionable in a cycle
- **THEN** the system SHALL select at most one candidate for production auto-apply and SHALL archive, branch, defer, or mark manual-review for the others.

### Requirement: Risk decision is auditable
The risk gate SHALL write a machine-readable risk report before apply, branch activation, or block.

#### Scenario: Risk gate completes
- **WHEN** the risk gate allows or blocks a patch
- **THEN** the system SHALL write the decision, reasons, matched allowlist/denylist rules, risk tier, target files, and required review class to the candidate archive.

## ADDED Requirements

### Requirement: Tiered genome mutation policy
The system SHALL classify mutable genome targets by tier before patch generation or apply.

#### Scenario: Prompt or skill target is proposed
- **WHEN** a candidate targets global prompts, skills, or extension behavior
- **THEN** the risk gate SHALL classify it at least Tier 2 and require manual review unless explicitly allowlisted by config and covered by passing evals.
