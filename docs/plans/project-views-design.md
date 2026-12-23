# Design: let visitors choose how Featured Projects are displayed

Status: approved by Mostafa on 2026-12-22. Plan: [project-views.md](project-views.md).

## Why
Two finished redesigns are not deployed. Instead of replacing the live design
with one of them, a button lets each visitor choose between all three.

## What is live today
GitHub Pages runs `main` at `eb3a276`, deployed 2026-12-02. `new-look` is the
same site without that last commit, which only updated the resume PDF.

## Views
| View | Home section from | Details page |
|---|---|---|
| Grid | `main` | Classic |
| Depth stack | `plan/depth-stack` | Classic |
| Gallery wall (default) | `plan/depth-gallery-studio-split` | Studio Split |

"Classic" is the page in `plan/depth-stack`: the live page plus the fix that
keeps the pinned video clickable after scrolling. Depth stack never had a page of
its own, so three views need two pages, not three.

## Behaviour
- A "Change view" button sits in the Featured Projects header. It opens a small
  menu with the three names and a check on the current one.
- Choosing a view swaps the section at once and keeps the header in place.
- The choice is saved in the browser. New visitors get Gallery wall
  (Mostafa's change, 2026-12-23; it was Grid).
- Project links stay the same (`/#/projects/<slug>`). A shared link opens the page
  that matches the visitor's own saved view, or Studio Split when there is none.
- Works in Arabic and English, light and dark, on phones, and by keyboard.

## Approaches considered
1. One app, separate display files, **own details page per view: chosen.** The
   visitor gets each design complete. Cost: two details pages to maintain.
2. One details page for all views. Less code, but Grid visitors would lose the
   page they see today.
3. Three deployed sites. No merge, but every switch reloads the site and every
   fix is made three times.

## How it is built
- Branch `feature/project-views` starts from `plan/depth-gallery-studio-split` and
  merges `plan/depth-stack`, so both histories are kept.
- `ProjectViewController` copies the `ThemeController` pattern and is handed out by
  `AppScope`.
- `FeaturedProjectsSection` keeps the header and the button. Each view is its own
  sliver file, and only the chosen one is built.
- The router picks the Classic or the Studio Split page from the current view.
- The menu uses Flutter's `MenuAnchor`. No new package.
- Shared once: video player and controls, posters, translations, project data.

## Risks
- The two branches conflict in 17 files.
- Four widgets that Grid and Classic need were deleted in the Studio Split branch.
  The merge drops them **without a conflict**, so they must be restored by hand:
  `landscape_project_frame`, `project_media_frame`, `project_platform_gallery`,
  `screens_gallery`.
- The shared video player and project data come from Studio Split. Classic must
  be compared with the live site to catch visual changes.

## Done when
- The tests of all three designs pass, plus new ones for switching, remembering
  the choice and opening the right details page.
- All three are checked with real clicks on phone and desktop, in Arabic and
  English, light and dark, against a release build.
- Mostafa has reviewed it. Only then is it merged into `main`, which deploys it.

## Not included
A URL parameter for the view, changing the default later, view-count analytics,
and any redesign of the three displays.
