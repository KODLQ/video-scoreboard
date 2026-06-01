## Manual QA Checklist

### Large File Handling

- [ ] Import a video longer than 60 minutes and verify playback starts within acceptable time.
- [ ] Drag overlay repeatedly during playback and confirm no UI freeze.
- [ ] Export large file and verify progress updates at least every few seconds.

### Aspect Ratio Coverage

- [ ] Test 16:9 source and verify overlay remains inside frame during drag.
- [ ] Test 9:16 source and verify snap guides still work at edges/center.
- [ ] Test 1:1 source and verify overlay text remains readable and unclipped.

### Export Correctness

- [ ] Verify exported file contains visible scoreboard overlay.
- [ ] Compare preview location vs exported location for top-left, center, and bottom-right placements.

### Accessibility

- [ ] Navigate template and score controls using keyboard only.
- [ ] Verify controls have readable accessibility labels with VoiceOver.
