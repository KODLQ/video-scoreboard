## ADDED Requirements

### Requirement: Apple-Native Implementation
The system SHALL be implemented with Swift and Apple-supported macOS media/UI frameworks.

#### Scenario: Build stack selection
- **WHEN** the application modules are implemented
- **THEN** UI and media workflows use Swift and Apple-native frameworks (for example SwiftUI/AppKit and AVFoundation).

### Requirement: Interactive Scoreboard Overlay Placement
The system SHALL let users place a scoreboard overlay directly on top of the video preview.

#### Scenario: Drag scoreboard on preview
- **WHEN** a user drags the scoreboard overlay
- **THEN** the overlay position updates in real time
- **AND** the overlay remains constrained to visible preview bounds.

### Requirement: Overlay Position Persistence
The system SHALL persist overlay transform settings in the project.

#### Scenario: Reopen project restores placement
- **WHEN** a user saves and reopens a project
- **THEN** the scoreboard appears at the same position, scale, and anchor as last saved.

### Requirement: Live Score Rendering
The system SHALL update overlay text/elements immediately when score values change.

#### Scenario: Update points during playback
- **WHEN** a user increments or decrements a score field
- **THEN** the previewed overlay reflects the updated value without restarting playback.

### Requirement: Set Progress Visibility
The system SHALL clearly communicate won sets and current set progression in set-based modes.

#### Scenario: Display set slots
- **WHEN** a set-based template is active
- **THEN** the overlay displays per-set slot indicators in a `Player 1` / `Player 2` row format
- **AND** won sets are visually distinguished from current and upcoming sets.

### Requirement: Automatic Set Rollover
The system SHALL automatically award sets and advance to the next set when win conditions are met for supported sport templates.

#### Scenario: Win condition reached
- **WHEN** a player reaches the configured set/game target with required margin
- **THEN** that player's set counter increments
- **AND** current set points/games reset for the next set unless the match is already won.

### Requirement: Burned-In Overlay Export
The system SHALL include the scoreboard overlay in exported video output.

#### Scenario: Export with overlay
- **WHEN** a user exports a video
- **THEN** each rendered frame includes the configured scoreboard overlay at the previewed transform.
