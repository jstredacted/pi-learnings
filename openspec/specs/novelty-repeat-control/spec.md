# novelty-repeat-control Specification

## Purpose
TBD - created by archiving change add-guarded-auto-mutation-loop. Update Purpose after archive.
## Requirements
### Requirement: Novelty gate
The system SHALL evaluate candidate novelty before patch generation or auto-apply.

#### Scenario: Candidate is novel and testable
- **WHEN** a candidate addresses a new issue or meaningfully improves an existing capability and has a concrete eval plan
- **THEN** the novelty gate SHALL allow it to proceed to patch generation.

#### Scenario: Candidate duplicates recent work
- **WHEN** a candidate repeats a recent mutation class without new evidence or improved eval coverage
- **THEN** the novelty gate SHALL block auto-apply and archive it as duplicate/noop.

### Requirement: Theoretical probe restraint
The system SHALL block purely theoretical observability probes when there is no current evidence of failure, repeated unknown signature, policy violation, provider/cycle failure, or user-correction cluster.

#### Scenario: Health is green and idea is only theoretical
- **WHEN** all structured probes are healthy and a candidate only describes a possible false negative without evidence
- **THEN** the system SHALL not auto-apply it.

### Requirement: Healthy-state exploration remains possible
The system SHALL allow novel, low-risk, testable improvements even when current health probes are green.

#### Scenario: Green health with useful improvement
- **WHEN** all probes are healthy but the scout proposes a novel, testable, low-risk improvement
- **THEN** the system MAY proceed through risk gate and evals instead of forcing `scout_noop`.

