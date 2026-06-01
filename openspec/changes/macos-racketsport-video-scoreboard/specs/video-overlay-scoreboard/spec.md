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

### Requirement: Burned-In Overlay Export
The system SHALL include the scoreboard overlay in exported video output.

#### Scenario: Export with overlay
- **WHEN** a user exports a video
- **THEN** each rendered frame includes the configured scoreboard overlay at the previewed transform.
