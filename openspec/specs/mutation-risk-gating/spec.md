# mutation-risk-gating Specification

## Purpose
TBD - created by archiving change add-guarded-auto-mutation-loop. Update Purpose after archive.
## Requirements
### Requirement: Risk gate before apply
The system SHALL run a risk gate before applying any candidate patch.

#### Scenario: Low-risk allowlisted patch
- **WHEN** a patch is low-risk, testable, and only targets allowlisted paths
- **THEN** the risk gate SHALL allow it to proceed to snapshot and apply.

#### Scenario: Protected path patch
- **WHEN** a patch targets credentials, auth config, shell profiles, provider config, LaunchAgents, database writes, memory-wiki content rewrites, or destructive operations
- **THEN** the risk gate SHALL block auto-apply and SHALL mark the candidate manual-review.

### Requirement: Max one auto-mutation per cycle
The system SHALL apply at most one automatic mutation per scout cycle.

#### Scenario: Multiple candidates are generated
- **WHEN** more than one candidate is actionable in a cycle
- **THEN** the system SHALL select at most one candidate for auto-apply and SHALL archive or defer the others.

### Requirement: Risk decision is auditable
The risk gate SHALL write a machine-readable risk report before apply or block.

#### Scenario: Risk gate completes
- **WHEN** the risk gate allows or blocks a patch
- **THEN** the system SHALL write the decision, reasons, matched allowlist/denylist rules, and target files to the candidate archive.

