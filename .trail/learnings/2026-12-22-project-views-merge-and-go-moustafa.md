---
title: What the depth-stack merge silently dropped, and why go replaced push
author: Moustafa-Mahmoud9
date: 2026-12-22
branch: feature/project-views
touches:
  - docs/plans/project-views.md
  - lib/presentation/sections/featured_projects.dart
  - lib/presentation/sections/featured/project_grid.dart
  - lib/presentation/sections/featured/depth_stack.dart
  - lib/presentation/sections/featured/gallery_wall.dart
  - lib/presentation/pages/classic_project_page.dart
  - lib/core/router/app_router.dart
  - lib/presentation/widgets/project_view_menu.dart
---

## Decided
Merging `plan/depth-stack` into the Studio Split branch keeps the Studio Split
side of every conflict, so the merge itself quietly drops whatever only the
depth-stack branch had: `ScreensGallery`, `ProjectMediaFrame`,
`LandscapeProjectFrame` and `ProjectPlatformGallery` were deleted by the Studio
Split branch, so they came back by hand from `plan/depth-stack` and their tests
were rewritten, not merged. `ProjectPoster` lost the depth-stack branch's
optional `fallback` widget (the mint stand-in for the two projects whose media
is missing on disk), so the merged file keeps the Studio Split
`LayoutBuilder`/`cacheWidth` decode and gains `fallback` back as a parameter:
`standIn = fallback ?? ProjectPlaceholder(accent: accent)` feeds the null path,
`frameBuilder` and `errorBuilder` alike. `featured_depth_stack_test.dart` and
`platform_gallery_test.dart` were deleted on the Studio Split branch and
modified on the depth-stack branch, which git reports as a modify/delete
conflict and nobody sees; they were brought back later as
`classic_project_page_test.dart`, `platform_gallery_test.dart` and
`classic_screens_gallery_test.dart`, each pinned to the view that reaches the
Classic details page.

`go` replaced `push` for opening a project because `push` leaves the address
at `/`: the visitor sees no `/projects/<slug>` in the bar, a reload lands back
on the home page, and pasting the address into a private window opens the
home page instead of the project. With `go` the address is the project, a
reload keeps it, and the browser's Back still returns to the previous project
because the router keeps the stack; the page's own Back button goes to Home,
as on the live site. Four places changed: the two taps in the gallery wall,
the related-work tile, and the Studio Split page's own link.

## Tried and ruled out
`MenuAnchor` does not move the focus into the menu when it opens: the anchor
keeps it, so the arrow keys walk the page instead of the menu and the menu
closes under the visitor's finger. `childFocusNode` does not help either, it
is only read when the anchor uses the root overlay. The fix is to request the
focus on the first menu item in a post-frame callback from `onOpen`, and to
give every `MenuItemButton` its own focus node, so `DirectionalFocusIntent`
finds the next item inside the menu's own focus scope.

## Watch out
A `StatelessWidget` that returns a sliver can sit in a `slivers:` list: Flutter
walks down the element tree to find the render object, so the header and the
chosen display can be grouped in one `SliverMainAxisGroup` and only the chosen
display is built. `Semantics(selected: …)` around a `MenuItemButton` puts the
flag on the annotation's own node, so the test has to read the node of the
`Semantics` widget, not of the `MenuItemButton`, and `SemanticsFlags.isSelected`
is a `Tristate`, not a `bool`.
