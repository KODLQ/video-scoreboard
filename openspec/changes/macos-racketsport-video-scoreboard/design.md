## Overview

The application is a macOS desktop editor optimized for adding scoreboard overlays to racket-sport videos. The user imports a video, selects or creates a scoring template, positions the scoreboard via direct manipulation, previews the result, and exports a rendered file with burned-in overlay.
Implementation is Swift-first and aligns with Apple development best practices.
The scoreboard layer supports sport-specific scoring behavior, visual style customization, and automatic set progression cues.

## Architecture

- App shell: SwiftUI-based macOS app with AppKit interop only where needed.
- Playback engine: AVFoundation-backed video playback (AVAsset/AVPlayer) with timeline control and frame stepping, optionally surfaced through AVKit-hosted player views.
- Overlay layer: CALayer/SwiftUI overlay scene above video preview, supporting drag, resize, and safe-area snapping.
- Template engine: schema-based template definitions for score modes and visual styles.
- Scoring rules engine: sport-aware rules for point caps, win-by-two checks, set rollover, and match completion.
- Render/export engine: AVFoundation composition/export pipeline (`AVMutableComposition`, `AVVideoComposition`, `AVAssetExportSession`) that merges decoded video frames and scoreboard overlay.
- Performance path: use VideoToolbox only for advanced performance tuning beyond AVFoundation defaults.

## Apple Best Practices

- Use MVVM-style state separation for testable UI logic.
- Use Swift concurrency (`async/await`) for export and long-running media tasks.
- Respect accessibility defaults (Dynamic Type where applicable, VoiceOver labels, keyboard navigation).
- Keep rendering and export work off the main thread to preserve responsive playback controls.
- Start with high-level media APIs first (AVFoundation/AVKit), then introduce lower-level APIs only when profiling demonstrates need.

## Platform References

- Apple Video technology overview: https://developer.apple.com/documentation/technologyoverviews/video
- AVFoundation: https://developer.apple.com/documentation/avfoundation
- AVKit: https://developer.apple.com/documentation/avkit
- VideoToolbox: https://developer.apple.com/documentation/videotoolbox

## Data Model

- Project
  - `sourceVideoPath`
  - `durationMs`
  - `canvasSize`
  - `activeTemplateId`
  - `overlayTransform` (`x`, `y`, `scale`, `anchor`)
  - `scoreState` (template-defined fields)
  - `setsToWin` (for squash/table tennis style modes)
  - `tennisGamesPerSet`
  - `tennisSetsToWin`
  - `squashScoringMode`
- Template
  - `id`, `name`, `sportMode`
  - `layout` (rows, columns, labels; includes set-grid and discipline-grid modes)
  - `style` (colors, fonts, opacity, corner radius)
  - `rules` (increment/decrement behavior, win conditions, optional point caps and capped fields)

## Interaction Design

- Video workspace shows preview and overlay handles.
- Scoreboard can be dragged anywhere inside preview bounds.
- Optional snap guides keep overlay aligned to corners/center lines.
- Template switch updates visual layout while preserving compatible score fields when possible.
- Score controls are keyboard-friendly for rapid point updates during review.
- Set-based layouts display `Player 1` and `Player 2` rows with per-set slots.
- Won sets are visually highlighted, and current active set is emphasized.
- Style controls allow quick visual customization (theme presets, opacity, corner radius).

## Export Flow

1. Validate source video and overlay state.
2. Resolve output settings (format, resolution, fps, bitrate).
3. Render frames with overlay composited at configured transform.
4. Encode output video and persist to selected destination.
5. Surface progress and completion/failure details.

## Tradeoffs

- Burned-in overlays maximize compatibility but are not editable after export.
- Frame-accurate rendering increases implementation complexity but is required for quality sports analysis output.

## Risks and Mitigations

- Risk: export performance is too slow on large videos.
  - Mitigation: provide quality presets and hardware-accelerated encode when available.
- Risk: template schema grows inconsistently across sports.
  - Mitigation: define a stable core schema with sport-specific extensions.
- Risk: automatic set rollover rules are perceived as incorrect for edge cases.
  - Mitigation: keep manual score controls available and document default win-by-two assumptions.
