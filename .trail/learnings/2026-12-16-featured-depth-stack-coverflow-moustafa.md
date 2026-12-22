---
title: Featured projects depth stack coverflow
author: Moustafa-Mahmoud9
date: 2026-12-16
branch: plan/depth-stack
touches:
  - docs/plans/featured-depth-stack.md
  - lib/presentation/sections/featured_projects.dart
  - lib/presentation/widgets/project_poster.dart
  - lib/l10n/app_en.arb
  - lib/l10n/app_ar.arb
  - test/presentation/featured_depth_stack_test.dart
  - test/presentation/design_pass_test.dart
  - test/presentation/projects_sections_test.dart
  - test/presentation/round_two_layout_test.dart
---

## Decided
The Featured Projects bento grid became a 3D depth stack: one transition
controller drives a fractional `position` for the whole fan and one controller
drives the idle float, every card's `rel` is recomputed from that position
each frame, and the cards are painted in depth order so the focused card is on
top of its neighbours. The card anatomy stays exactly what the plan asks for
(capture, title, subtitle, up to four chips); the per-project proof line moved
to a caption row under the stage, so the plan's card and the existing
design-pass test both survive without touching the project page. `ProjectPoster`
gained an optional `fallback` widget, so the designed mint fallback for
`new-courier-app` and `alkharj-business-guide` comes from `errorBuilder` while
the default stays `ProjectPlaceholder` and no other caller changes.

## Tried and ruled out
A `Transform` applies its matrix to its child only (`applyPaintTransform(child,
matrix)`), so measuring the transformed widget gives the untransformed rect:
key the card on the inner widget and measure that one, not the wrapper. The
plan's plain wrap rule (`rel > count/2` subtract, `rel < -count/2` add) breaks
once the position counter keeps counting past the last project, so the
distance is `(index - position + count/2) % count - count/2`, which lands on the
same value for every distance the plan describes. Six 44 px dot targets do not
fit beside the chevrons on a phone, so the dots are 14 px apart and decorative
there, out of semantics and focus, and only the chevrons stay reachable. The
`01 / 06` counter needs `Directionality(ltr)` so it does not reverse in Arabic,
and `Flexible` plus `FittedBox(scaleDown)` so a narrow row cannot overflow.
The haze blobs use whole-number multiples of the loop angle (x2, x3); the
prototype's 0.7 and 0.9 multiples make the second blob jump every 18 s.

## Watch out
`MediaQuery.disableAnimationsOf(context)` throws in `initState` and must be
read in `didChangeDependencies`; under reduced motion the stack also has to be
rendered flat, not just have its loops stopped. The counter and the dots
switch at the start of a transition while the input is ignored until it ends.
A `Transform` that only translates, rotates and scales still needs its own
`Opacity` inside the transform, and the card contents are passed through
`AnimatedBuilder.child` so a frame rebuild touches only the transform. The
landing page builds no `ProjectMediaFrame` and no `VideoPlatformPicker` at
all, so the store-badge and platform-picker assertions live on the project
page now, and the poster stills mean the home page requests no `.mp4`. The
cards are portrait phone captures cropped by `BoxFit.cover`, so `remix` shows
the least of its cover; `ProjectPoster` resolves the path against `Uri.base`
and needs the designed fallback to come from `errorBuilder`, because the two
projects without media still declare a cover and the load fails.
