## ADDED Requirements

### Requirement: Multiple Score Templates
The system SHALL support multiple scoreboard templates for different racket-sport scoring modes.

#### Scenario: Select scoring mode template
- **WHEN** a user chooses a template for tennis, padel, or badminton
- **THEN** the scoreboard layout and scoring fields update to match that mode.

### Requirement: Template Authoring
The system SHALL allow users to create and save custom scoreboard templates.

#### Scenario: Save custom template
- **WHEN** a user configures layout/style and chooses save
- **THEN** the template is persisted and available in future sessions.

### Requirement: Safe Template Switching
The system SHALL preserve compatible score fields when switching templates.

#### Scenario: Switch template mid-session
- **WHEN** a user switches from one template to another
- **THEN** shared score fields are retained
- **AND** incompatible fields are reset with explicit user-visible defaults.

### Requirement: Template Validation
The system SHALL validate template definitions before use in preview or export.

#### Scenario: Invalid template is blocked
- **WHEN** a template is missing required layout/style/rule fields
- **THEN** the template cannot be activated
- **AND** the user sees actionable validation feedback.
