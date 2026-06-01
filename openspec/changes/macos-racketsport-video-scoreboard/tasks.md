## 1. Foundation

- [x] 1.1 Bootstrap Swift macOS app structure (SwiftUI + AppKit interop only where required).
- [x] 1.2 Add video playback module with import, play/pause, seek, and frame step.
- [x] 1.3 Add project state model for source file, overlay transform, template, and score state.
- [x] 1.4 Establish Apple best-practice architecture baseline (MVVM, concurrency model, accessibility checklist).
- [x] 1.5 Lock media stack baseline to AVFoundation/AVKit first, with VideoToolbox gated behind measured performance needs.

## 2. Overlay Scoreboard

- [x] 2.1 Implement overlay canvas above video preview.
- [x] 2.2 Implement drag-and-drop placement with boundary constraints.
- [x] 2.3 Add optional snap guides and anchor presets.
- [x] 2.4 Add live score controls that update overlay text/components.

## 3. Template Management

- [x] 3.1 Define template schema for layout, style, and scoring rules.
- [x] 3.2 Implement built-in templates for multiple modes (tennis, padel, badminton, squash to 9/11, table tennis to 11/21, racketlon 4x21).
- [x] 3.3 Implement create/edit/save template workflow.
- [x] 3.4 Implement template switching with score-state migration rules.
- [x] 3.5 Add in-app style controls for template appearance (theme colors, opacity, corner radius).

## 4. Export Pipeline

- [x] 4.1 Implement render pipeline to composite video frames with overlay.
- [x] 4.2 Implement export settings and destination picker.
- [x] 4.3 Implement encode progress, cancellation, and failure messaging.
- [ ] 4.4 Validate visual output matches preview positioning and styling.

## 5. Quality and Validation

- [x] 5.1 Add tests for transform math and template schema validation.
- [x] 5.2 Add integration tests for template switch and score updates.
- [ ] 5.3 Add end-to-end export verification on sample videos.
- [x] 5.4 Add a manual QA checklist for large files and unusual aspect ratios.
- [ ] 5.5 Validate macOS accessibility and keyboard workflows for scoreboard editing controls.
- [x] 5.6 Implement automatic set rollover logic (win-by-two and next-set progression for supported sports).
