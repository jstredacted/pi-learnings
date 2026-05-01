## ADDED Requirements

### Requirement: Knowledge distillation
The system SHALL support distilling user-provided URLs, files, or text into markdown knowledge entries with actionable principles.

#### Scenario: User provides a source
- **WHEN** Justin requests a source be learned
- **THEN** the system SHALL create a markdown entry with title, source, absorbed date, tags, and specific actionable principles.

### Requirement: Knowledge index
The system SHALL maintain an index of learned knowledge entries.

#### Scenario: Knowledge entry is saved
- **WHEN** a learned-knowledge markdown file is created or updated
- **THEN** the system SHALL update the index with ID, title, source, tags, file path, absorbed date, and principle count.

### Requirement: DGM context use
The DGM cycle SHALL use learned knowledge as bounded advisory context when relevant.

#### Scenario: Relevant knowledge exists
- **WHEN** a scout or builder cycle matches a learned-knowledge tag or topic
- **THEN** the system SHALL include the relevant principles in context without treating them as mandatory policy.
