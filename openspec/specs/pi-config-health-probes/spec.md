# pi-config-health-probes Specification

## Purpose
TBD - created by archiving change add-pi-learnings-supervised-self-learning. Update Purpose after archive.
## Requirements
### Requirement: Deterministic evidence collection
The cycle SHALL collect deterministic evidence about Pi config, sessions, extensions, pi-mem, AutoDream, and Pi Learnings state before invoking the LLM scout.

#### Scenario: Evidence run completes
- **WHEN** the cycle starts
- **THEN** it SHALL write `evidence.json` in the run directory before scout analysis.

### Requirement: Probes are scout inputs, not the full learning system
Deterministic probes SHALL provide evidence to the LLM scout, but SHALL NOT be treated as the only source of self-learning decisions.

#### Scenario: Known checks are green
- **WHEN** deterministic checks are green
- **THEN** the LLM scout MAY still report suspicious unknown patterns based on recent files, logs, sessions, or prior ledgers.

### Requirement: Probe evolution
The self-learning system SHALL allow the scout to propose new deterministic probes or evals when it discovers a blind spot.

#### Scenario: Blind spot detected
- **WHEN** the scout identifies that existing probes cannot detect a class of failure
- **THEN** it SHALL propose a candidate probe or eval package for Justin review.

