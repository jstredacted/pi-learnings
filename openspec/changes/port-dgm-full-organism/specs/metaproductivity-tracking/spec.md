## ADDED Requirements

### Requirement: Mutation impact tracking
The system SHALL track direct and descendant impact for kept mutations.

#### Scenario: Mutation is kept
- **WHEN** a mutation is kept
- **THEN** the system SHALL record direct eval deltas, touched capabilities, novelty score, and parent mutation references.

### Requirement: Metaproductivity score
The system SHALL compute a metaproductivity score from whether a mutation enables future kept mutations, eval coverage, or reusable capabilities.

#### Scenario: Descendant mutation succeeds
- **WHEN** a later mutation references or depends on an earlier mutation
- **THEN** the earlier mutation's descendant impact SHALL be updated.

### Requirement: Sampling guidance
The system SHALL use metaproductivity as advisory input for future mutation target selection.

#### Scenario: High-CMP area exists
- **WHEN** the scout or builder selects a mutation target
- **THEN** the system SHALL include high-metaproductivity areas as candidate context without overriding risk gates.
