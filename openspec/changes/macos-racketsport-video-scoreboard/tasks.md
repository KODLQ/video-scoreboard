## 1. Foundation

- [ ] 1.1 Bootstrap Swift macOS app structure (SwiftUI + AppKit interop only where required).
- [ ] 1.2 Add video playback module with import, play/pause, seek, and frame step.
- [ ] 1.3 Add project state model for source file, overlay transform, template, and score state.
- [ ] 1.4 Establish Apple best-practice architecture baseline (MVVM, concurrency model, accessibility checklist).
- [ ] 1.5 Lock media stack baseline to AVFoundation/AVKit first, with VideoToolbox gated behind measured performance needs.

## 2. Overlay Scoreboard

- [ ] 2.1 Implement overlay canvas above video preview.
- [ ] 2.2 Implement drag-and-drop placement with boundary constraints.
- [ ] 2.3 Add optional snap guides and anchor presets.
- [ ] 2.4 Add live score controls that update overlay text/components.

## 3. Template Management

- [ ] 3.1 Define template schema for layout, style, and scoring rules.
- [ ] 3.2 Implement built-in templates for at least three modes (tennis, padel, badminton).
- [ ] 3.3 Implement create/edit/save template workflow.
- [ ] 3.4 Implement template switching with score-state migration rules.

## 4. Export Pipeline

- [ ] 4.1 Implement render pipeline to composite video frames with overlay.
- [ ] 4.2 Implement export settings and destination picker.
- [ ] 4.3 Implement encode progress, cancellation, and failure messaging.
- [ ] 4.4 Validate visual output matches preview positioning and styling.

## 5. Quality and Validation

- [ ] 5.1 Add tests for transform math and template schema validation.
- [ ] 5.2 Add integration tests for template switch and score updates.
- [ ] 5.3 Add end-to-end export verification on sample videos.
- [ ] 5.4 Add a manual QA checklist for large files and unusual aspect ratios.
- [ ] 5.5 Validate macOS accessibility and keyboard workflows for scoreboard editing controls.
