---
title: Depth Gallery and Studio Split replace the bento grid and the framed gallery
author: Moustafa-Mahmoud9
date: 2026-12-16
branch: plan/depth-gallery-studio-split
touches:
  - docs/plans/featured-depth-gallery-studio-split.md
  - lib/presentation/sections/featured_projects.dart
  - lib/presentation/pages/project_page.dart
---

## Decided
The Featured Projects landing section is now the Depth Gallery: one wide band per
featured project, the plate alternating sides band to band, with no video on the
landing page at all. The project page is now the Studio Split: a pinned device
stage with a thumbnail rail on the start side, and a narrative column that owns
the story. The frame list on the stage is `screens` or `[cover]`, never both,
because `cover.jpg` is byte-identical to the first screen. `ProjectPlatformGallery`,
`LandscapeProjectFrame`, `ProjectMediaFrame` and `ScreensGallery` had no users left
and were deleted with their tests.

## Tried and ruled out
A scroll-driven parallax measured with `RenderBox.localToGlobal` gave a stale
value: a scroll notification arrives before the viewport has moved, so the band
read its old position and the opacity never left 25%. The progress is now derived
from the scroll offset and the band's own reveal offset
(`RenderAbstractViewport.getOffsetToReveal`), which is stable. An `AnimatedSize`
with a zero duration re-dirties itself while it is being laid out, so the
Technical-notes accordion drops the animation entirely under reduced motion
instead of shortening it. A `late final AnimationController` that is only
touched in `dispose()` still creates a ticker; the halo's breathe is now created
only when motion is allowed.

## Watch out
`profile.jpg` is still missing, and `new-courier-app` and `alkharj-business-guide`
declare media that does not exist on disk — the plate, the stage and the
related-work cards fall back to the designed `TypeTile`, but the walkthrough
player still shows the neutral placeholder for a missing poster. The new
`facts`, `stats`, `notes` and every Arabic translation are drafted from the
prototype and the résumé data: Mostafa must confirm every number before it
ships. The portrait captures are portrait: never put one in a landscape box.

## Reviewing the web build locally
A `--wasm` build renders through skwasm, which needs `SharedArrayBuffer`, so the
page stays on the HTML splash forever unless the server sends
`Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy:
require-corp`. A plain `python -m http.server` is not enough: it also serves
`.mjs` as `text/plain`, which breaks the dynamic import with "Failed to fetch
dynamically imported module". Web deep links are hash URLs (`/#/projects/<slug>`),
so a review server must fall back to `index.html` for unknown paths as well.
For the visual pass, drive the release build with `playwright-core` plus the
installed Chrome (`executablePath`, `headless: true`): it gives exact viewport
widths, `prefers-color-scheme`, and seeded `localStorage`
(`flutter.languageCode`, `flutter.themeMode`) that the app reads on start.
Scroll with `mouse.move` to the viewport centre first — a wheel event outside
the viewport does nothing.
