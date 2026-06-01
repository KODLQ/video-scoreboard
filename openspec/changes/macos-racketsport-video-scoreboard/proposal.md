## Why

Racketsport players and coaches need a fast way to produce match-analysis videos with an on-screen score. Existing editors are either too complex or require external compositing steps.

## What Changes

- Build a Swift-based macOS desktop app focused on racket-sport video review and score overlays.
- Add a timeline-based video player with play/pause, seek, and frame-accurate stepping.
- Add drag-and-drop scoreboard placement directly on top of the preview.
- Add template support for different scoring modes (for example tennis game/set, padel, badminton).
- Add export pipeline that burns the selected scoreboard overlay into the output video.
- Follow Apple platform best practices for architecture, accessibility, media handling, and performance.

## Capabilities

### New Capabilities
- `video-overlay-scoreboard`: Interactive placement and rendering of scoreboard overlays on video.
- `template-management`: Create, edit, save, and reuse scoreboard templates for multiple scoring modes.

### Modified Capabilities
- None.

## Impact

- New Swift macOS app shell and Apple-native video-processing stack.
- New overlay compositor and template persistence model.
- New export pipeline with progress/error handling.
- QA impact: functional tests for overlay placement, template switching, and export correctness.
