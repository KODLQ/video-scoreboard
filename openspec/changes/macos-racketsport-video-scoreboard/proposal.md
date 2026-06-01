## Why

Racketsport players and coaches need a fast way to produce match-analysis videos with an on-screen score. Existing editors are either too complex or require external compositing steps.

## What Changes

- Build a Swift-based macOS desktop app focused on racket-sport video review and score overlays.
- Add a timeline-based video player with play/pause, seek, and frame-accurate stepping.
- Add drag-and-drop scoreboard placement directly on top of the preview.
- Add template support for multiple scoring modes, including:
  - Tennis with configurable games-per-set and sets-to-win.
  - Squash traditional to 9 and PAR to 11.
  - Table tennis to 11 and to 21.
  - Racketlon with four disciplines (table tennis, badminton, squash, tennis) to 21 each.
- Add export pipeline that burns the selected scoreboard overlay into the output video.
- Add template styling controls (color theme, opacity, corner radius).
- Add clear set progression rendering (`Player 1: 0 0 0` / `Player 2: 0 0 0`) with won/current set highlighting.
- Add automatic set rollover and next-set progression based on sport-specific win rules.
- Follow Apple platform best practices for architecture, accessibility, media handling, and performance.

## Capabilities

### New Capabilities
- `video-overlay-scoreboard`: Interactive placement and rendering of scoreboard overlays on video.
- `template-management`: Create, edit, save, and reuse scoreboard templates for multiple scoring modes.

### Modified Capabilities
- None.

## Impact

- New Swift macOS app shell and Apple-native video-processing stack.
- New overlay compositor and template persistence model, including style configuration.
- New export pipeline with progress/error handling.
- QA impact: functional tests for overlay placement, template switching, auto set progression, and export correctness.
