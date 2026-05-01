## MODIFIED Requirements

### Requirement: Novelty gate
The system SHALL evaluate candidate novelty before patch generation, auto-apply, branch creation, or exploration promotion.

#### Scenario: Candidate is novel and testable
- **WHEN** a candidate addresses a new issue or meaningfully improves an existing capability and has a concrete eval plan
- **THEN** the novelty gate SHALL allow it to proceed to patch generation or branch evaluation.

#### Scenario: Candidate duplicates recent work
- **WHEN** a candidate repeats a recent mutation class without new evidence, improved eval coverage, or exploration value
- **THEN** the novelty gate SHALL block auto-apply and archive it as duplicate/noop or stepping-stone.

### Requirement: Theoretical probe restraint
The system SHALL block purely theoretical observability probes when there is no current evidence of failure, repeated unknown signature, policy violation, provider/cycle failure, user-correction cluster, or exploration-mode justification.

#### Scenario: Health is green and idea is only theoretical
- **WHEN** all structured probes are healthy and a candidate only describes a possible false negative without evidence
- **THEN** the system SHALL not auto-apply it.

### Requirement: Healthy-state exploration remains possible
The system SHALL allow novel, low-risk, testable improvements and exploration variants even when current health probes are green.

#### Scenario: Green health with useful improvement
- **WHEN** all probes are healthy but the scout proposes a novel, testable, low-risk improvement
- **THEN** the system MAY proceed through risk gate and evals instead of forcing `scout_noop`.

## ADDED Requirements

### Requirement: Low-novelty streak detection
The system SHALL detect repeated low-novelty mutation patterns and recommend exploration or new eval coverage.

#### Scenario: Low novelty repeats
- **WHEN** recent cycles repeatedly target the same motif or file without improving eval coverage
- **THEN** the novelty tracker SHALL record a stuck-pattern warning and feed it into the next scout context.
