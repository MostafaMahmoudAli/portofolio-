---
title: Video seeking on the flutter run dev server
author: Moustafa-Mahmoud9
date: 2026-12-22
branch: plan/depth-stack
cost: { minutes: 21, tokens: 179633 }
touches:
  - tool/serve_web.py
  - lib/presentation/widgets/project_video_player.dart
---

## Decided
Outside release, seekableVideoUri fetches the whole video into a blob URL, because flutter run's server ignores Range requests (video.seekable is [0,0], so slider and ±5s do nothing). Release keeps streaming: GitHub Pages supports ranges. tool/serve_web.py serves build/web with ranges.
## Tried and ruled out
Not a hit-testing problem: real clicks reach the slider and buttons on a Range-capable server, over the video platform view.
## Watch out
`1 << 53` is 0 when compiled to JavaScript (debug and the dart2js fallback) but correct in Wasm and VM tests; it made every video clock read 0:00. `flutter run --release` still cannot seek. `flutter test --platform chrome` failed to load the suite here.
A Slider fills any bounded height: in the wide one-row controls it stretched the bar over the whole video and any click seeked, so it is held to 48px. The buffering veil must sit under the controls, inside IgnorePointer, and follow the controller.
