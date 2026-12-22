# Project Views Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans (or superpowers:subagent-driven-development) to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Without those skills, do the tasks in order and tick each step.

**Goal:** Let visitors choose how Featured Projects are displayed: Grid, Depth stack or Gallery wall, each with its own details page.

**Architecture:** Merge the two finished design branches, keeping all three displays as separate sliver files behind one `FeaturedProjectsSection`. A saved `ProjectViewController` decides which display is built and which details page the router opens.

**Tech Stack:** Flutter 3.41.6 web (Wasm), go_router, shared_preferences, Material `MenuAnchor`. No new packages.

**Spec:** [project-views-design.md](project-views-design.md). Read it first.

## Global Constraints

- Work on `feature/project-views`. One local commit per task. **Never push, open a PR, or touch `main`**: a push to `main` deploys the live site, and Mostafa reviews first.
- Flutter is not on PATH. In Git Bash: `F=/c/Users/El3atty/fvm/versions/3.41.6/bin/flutter.bat`, `DART=/c/Users/El3atty/fvm/versions/3.41.6/bin/dart.bat`.
- Format only files you wrote, by name. Never format a folder: it rewrites unrelated files.
- Default view is **Grid**. Order everywhere: Grid, Depth stack, Gallery wall.
- Every string is in both `app_en.arb` and `app_ar.arb`; run `$F gen-l10n` after editing them (the generated Dart files are tracked).
- Use `EdgeInsetsDirectional`/`AlignmentDirectional`; layouts must hold at 375, 800 and 1440 px in both languages.
- Do not redesign any display. Moved code changes only where this plan says so.
- `AppScope.of` does **not** subscribe the caller to changes. A widget that must react to the view listens to the controller itself.

**Full suite (used by every task), two halves at once:**

```bash
$F test --no-pub --total-shards 2 --shard-index 0 & a=$!
$F test --no-pub --total-shards 2 --shard-index 1 & b=$!
wait $a; ea=$?; wait $b; eb=$?; echo "$ea $eb"   # must print: 0 0
$DART analyze lib test                              # must print: No issues found!
```

## Review Focus

1. Switching away from Grid while a video is loading or playing: no exception, no leaked controller (Task 5).
2. A saved value this version does not know: opens Grid, does not crash (Task 2).
3. Changing the view, then reopening the same project: opens the new view's page, not the old one (Task 4).
4. Switching between displays of very different heights: the header does not move (Task 5).
5. Arabic at 375 px: title, button and open menu all fit (Task 5).

## Facts already checked

A trial merge was built and tested on 2026-12-22 and then thrown away. With the Task 1 resolution, analysis is clean and 318 tests pass. The old designs' own tests were also run on the merged code: all pass except four, and each cause is known (Tasks 3 and 4). If you see other failures, something was merged differently.

## File map

| File | Role |
|---|---|
| `lib/core/project_view/project_view_controller.dart` | new: `ProjectView` and its saved controller |
| `lib/presentation/sections/featured_projects.dart` | header, button, picks the display |
| `lib/presentation/sections/featured/project_grid.dart` | new: the display now on `main` |
| `lib/presentation/sections/featured/depth_stack.dart` | new: from `plan/depth-stack` |
| `lib/presentation/sections/featured/gallery_wall.dart` | new: from `plan/depth-gallery-studio-split` |
| `lib/presentation/widgets/project_view_menu.dart` | new: the "Change view" button |
| `lib/presentation/pages/classic_project_page.dart` | new: details page for Grid and Depth stack |
| `lib/presentation/pages/project_page.dart` | stays the Studio Split page, for Gallery wall |
| `lib/core/router/app_router.dart` | picks the page |

---

### Task 1: Merge the two designs

**Files:** the 17 conflicts; restore `lib/presentation/widgets/{landscape_project_frame,project_media_frame,project_platform_gallery,screens_gallery}.dart`.

**Interfaces — Produces:** `ProjectPoster({Key? key, required String? path, Color? accent, Widget? fallback})`; the four restored widgets. The site still shows the Gallery wall and Studio Split.

- [ ] **Step 1: Merge without committing.** Expected: 17 `CONFLICT` lines.

```bash
git status --short --branch     # on feature/project-views, clean
git merge --no-commit --no-ff plan/depth-stack
```

- [ ] **Step 2: Keep this branch's side of every conflict.** The other side comes back as separate files in Tasks 3 and 4. The `prototype_featured/` files are never shipped.

```bash
git checkout --ours -- $(git diff --name-only --diff-filter=U | grep -v platform_gallery_test)
git rm -f test/presentation/platform_gallery_test.dart test/presentation/featured_depth_stack_test.dart
```

Both tests return in Tasks 3 and 4, once the code they test is wired in.

- [ ] **Step 3: Restore four widgets the merge deletes without any conflict.** Grid and the Classic page need them.

```bash
for f in landscape_project_frame project_media_frame project_platform_gallery screens_gallery; do
  git show plan/depth-stack:lib/presentation/widgets/$f.dart > lib/presentation/widgets/$f.dart
done
```

- [ ] **Step 4: Combine both changes in `project_poster.dart`.** Keep this branch's `LayoutBuilder`/`cacheWidth` version and add depth-stack's `final Widget? fallback`. Inside `build`, `final standIn = fallback ?? ProjectPlaceholder(accent: accent);` replaces all three `ProjectPlaceholder(accent: accent)` uses: null path, `frameBuilder`, `errorBuilder`.

- [ ] **Step 5: Check nothing was lost.** `git grep -n '<<<<<<<\|>>>>>>>' -- lib test prototype_featured .trail` prints nothing. `grep -c _MinWidth lib/app.dart` is not 0. `grep -c projectPosition lib/l10n/app_en.arb lib/l10n/app_ar.arb` is not 0 for either.

- [ ] **Step 6: Run the full suite.** Expected: `0 0`, 318 tests, analysis clean.

- [ ] **Step 7: Commit.** `git add -A lib test prototype_featured .trail && git commit -m "Merge plan/depth-stack into project views"`

---

### Task 2: Remember the chosen view

**Files:**
- Create: `lib/core/project_view/project_view_controller.dart`
- Modify: `lib/core/app_scope.dart`, `lib/app.dart`, `lib/main.dart`
- Test: `test/core/controllers_test.dart`; and every place that builds the app: `test/app_test.dart`, `test/presentation/{about_section,hero_section,more_projects,nav_bar,projects_sections,project_page}_test.dart`

**Interfaces — Produces:**

```dart
enum ProjectView { grid, stack, wall }

class ProjectViewController extends ValueNotifier<ProjectView> {
  ProjectViewController(SharedPreferences prefs);   // pref key: 'projectView'
  void select(ProjectView view);                    // sets value, saves view.name
}
// AppScope: required this.projectView          (final ProjectViewController)
// PortfolioApp: required this.projectViewController
// test helper pumpPage(...): ProjectView view = ProjectView.wall
```

- [ ] **Step 1: Write the failing tests** in `controllers_test.dart`:

```dart
group('ProjectViewController', () {
  test('starts from the grid when nothing is saved', () async {
    expect(ProjectViewController(await prefsWith({})).value, ProjectView.grid);
  });
  test('an unknown saved view falls back to the grid', () async {
    final prefs = await prefsWith({'projectView': 'carousel'});
    expect(ProjectViewController(prefs).value, ProjectView.grid);
  });
  test('the choice is remembered', () async {
    final prefs = await prefsWith({});
    ProjectViewController(prefs).select(ProjectView.wall);
    expect(ProjectViewController(prefs).value, ProjectView.wall);
  });
});
```

- [ ] **Step 2: Run** `$F test --no-pub test/core/controllers_test.dart`. Expected: does not compile, `ProjectViewController` is undefined.

- [ ] **Step 3: Implement the controller**, shaped like `lib/core/theme/theme_controller.dart`. Read with `ProjectView.values.asNameMap()`.

- [ ] **Step 4: Pass it through** `main.dart` → `PortfolioApp` → `AppScope`. Include it in `updateShouldNotify`. Do **not** add it to the `Listenable.merge` in `app.dart`: that would rebuild the whole app on every switch.

- [ ] **Step 5: Update the tests that build the app.**
  - `pumpPage` in `project_page_test.dart` gets the `view` parameter above, seeds `{'projectView': view.name}` and disposes the controller. Its default is `wall` because the tests already using it describe that design.
  - `projects_sections_test.dart` seeds `'projectView': 'wall'` for the same reason.
  - The other files pass `ProjectViewController(prefs)` and keep the default.

- [ ] **Step 6: Run the full suite.** Expected: `0 0`, 321 tests.

- [ ] **Step 7: Commit.** `git commit -m "Remember the visitor's project view"`

---

### Task 3: Three displays behind one section

**Files:**
- Create: `lib/presentation/sections/featured/{project_grid,depth_stack,gallery_wall}.dart`
- Modify: `lib/presentation/sections/featured_projects.dart`
- Test: create `test/presentation/project_grid_test.dart`, `test/presentation/featured_depth_stack_test.dart`, `test/presentation/featured_view_test.dart`

**Interfaces**
- Consumes: `AppScope.of(context).projectView`, `pumpPage(view:)`.
- Produces: `ProjectGridView`, `DepthStackView`, `GalleryWallView`, each `const X({Key? key, required List<Project> projects})`, a `StatelessWidget` that builds a **sliver**. `FeaturedProjectsSection({Key? key, Key? headerKey})` is unchanged for callers.

- [ ] **Step 1: Bring in the code.**

```bash
W=lib/presentation/sections; mkdir -p $W/featured
fix() { sed "s#'../../core#'../../../core#;s#'../../l10n#'../../../l10n#;s#'../widgets#'../../widgets#"; }
git show main:$W/featured_projects.dart             | fix > $W/featured/project_grid.dart
git show plan/depth-stack:$W/featured_projects.dart | fix > $W/featured/depth_stack.dart
fix < $W/featured_projects.dart                           > $W/featured/gallery_wall.dart
```

- [ ] **Step 2: Write the failing test** `featured_view_test.dart`. For each view, `pumpPage(location: '/', view: view, reducedMotion: true)`, scroll until `FeaturedProjectsSection` is built, then:

```dart
expect(find.byType(ProjectGridView, skipOffstage: false),
    view == ProjectView.grid ? findsOneWidget : findsNothing);
expect(find.byType(DepthStackView, skipOffstage: false),
    view == ProjectView.stack ? findsOneWidget : findsNothing);
expect(find.byType(GalleryWallView, skipOffstage: false),
    view == ProjectView.wall ? findsOneWidget : findsNothing);
expect(find.text('Featured Projects'), findsOneWidget);
```

- [ ] **Step 3: Run it.** Expected: does not compile, `ProjectGridView` is undefined.

- [ ] **Step 4: Turn each copied `FeaturedProjectsSection` into its view.** Rename it per Interfaces. Remove its `headerKey`, the sorting of `featured`, the outer `SliverPadding` and the header sliver; use `projects` instead. Keep everything below the header exactly as it is, including the wall's `featuredProjectsIntro` text and every private widget and key. Where more than one sliver remains, return a `SliverMainAxisGroup`.

- [ ] **Step 5: Rewrite `FeaturedProjectsSection`.** It keeps the 1200 px `SliverPadding`, the sort by `order`, and the header with `headerKey`. A `ValueListenableBuilder<ProjectView>` around them picks the view with an exhaustive `switch`. Header padding: top 96; bottom 40 for stack, 6 for grid and wall.

- [ ] **Step 6: Bring back the tests of the two other displays.** Every `helpers.pumpPage` call gets the matching `view:`.
  - `featured_depth_stack_test.dart`: the whole file from `plan/depth-stack`, `view: ProjectView.stack`. Until Task 4 it opens the Studio Split page, so leave its `ProjectPage` references alone here. Add from the same branch: `the depth stack centres the active card at $width` (`round_two_projects_test.dart`), `the featured projects fan out` (`projects_sections_test.dart`), `the featured card fits 1440x900` (`enhancements_test.dart`).
  - `project_grid_test.dart`, from `main`, `view: ProjectView.grid`: `the featured projects are a bento grid` and `store links are grouped under their label` (`projects_sections_test.dart`), `last bento tile fills its row at $width` (`round_two_projects_test.dart`), `first featured card fits 520 px at 1440x900` (`enhancements_test.dart`).
  - Tests that came from `projects_sections_test.dart` use that file's own `pumpApp`; switch them to `helpers.pumpPage`.
  - Do **not** bring the old `cover request starts only when visible` test. It casts to `NetworkImage`, but posters are now a `ResizeImage`, and this branch already has the updated version.

- [ ] **Step 7: Run the full suite.** Expected: `0 0`, analysis clean.

- [ ] **Step 8: Commit.** `git commit -m "Put the three project displays behind one section"`

---

### Task 4: Each view opens its own details page

**Files:**
- Create: `lib/presentation/pages/classic_project_page.dart`
- Modify: `lib/core/router/app_router.dart`, `lib/presentation/sections/featured/gallery_wall.dart`, `lib/presentation/pages/project_page.dart`, `lib/presentation/widgets/project_related_work.dart`
- Test: create `test/presentation/{classic_project_page,platform_gallery,classic_screens_gallery,project_view_routes}_test.dart`; modify `featured_depth_stack_test.dart`

**Interfaces**
- Consumes: `ProjectView`, `AppScope.projectView`, `pumpPage(view:)`.
- Produces: `ClassicProjectPage({Key? key, required String slug, VideoPlatform? platform})`, the same parameters as `ProjectPage`.

- [ ] **Step 1: Bring in the Classic page.** Take it from `plan/depth-stack`, not `main`: only that copy has the fix for clicks after scrolling.

```bash
git show plan/depth-stack:lib/presentation/pages/project_page.dart \
  | sed 's/\bProjectPage\b/ClassicProjectPage/g;s/_ProjectPageState/_ClassicProjectPageState/g' \
  > lib/presentation/pages/classic_project_page.dart
```

- [ ] **Step 2: Write the failing tests** in `project_view_routes_test.dart`:
  - `$view opens its own details page`, for each view at `/projects/remix`: `wall` finds one `ProjectPage` and no `ClassicProjectPage`; `grid` and `stack` the reverse.
  - `changing the view changes the page a project opens`: start on `/projects/remix` with `wall`; `router.go('/')`; `AppScope.of(context).projectView.select(ProjectView.grid)`; `router.go('/projects/remix')`; expect one `ClassicProjectPage`, no `ProjectPage`.
  - `opening a project from the wall updates the address`: record `SystemChannels.navigation` calls with `tester.binding.defaultBinaryMessenger.setMockMethodCallHandler` (clear it in `addTearDown`), tap the `gallery-band-egypt-abroad` band on `/`, then expect the last `routeInformationUpdated` call to have `uri` equal to `/projects/egypt-abroad`.

- [ ] **Step 3: Run it.** Expected: the `grid` and `stack` cases fail because they find `ProjectPage`; the address test fails with `/`.

- [ ] **Step 4: Pick the page in the router.** In the `projects/:slug` `pageBuilder`, switch on `AppScope.of(context).projectView.value`: `wall` → `ProjectPage`; `grid` and `stack` → `ClassicProjectPage`. Same `key`, `slug` and `platform` for both. An unknown slug still shows `NotFoundPage`.

- [ ] **Step 5: Replace `context.push('/projects/…')` with `context.go(…)`** in the four places it appears: two in `gallery_wall.dart`, one each in `project_page.dart` and `project_related_work.dart`. `push` leaves the browser address at `/`, so the page cannot be shared or reloaded. This replaces §9.7 of `featured-depth-gallery-studio-split.md`. The page's own Back button now goes to Home, as on the live site; the browser's Back still returns to the previous project. The existing wall and Studio Split tests were checked with this change and pass.

- [ ] **Step 6: Bring back the Classic page's tests** from `plan/depth-stack`, with `ProjectPage` → `ClassicProjectPage` and `view: ProjectView.grid`, using the helpers in `project_page_test.dart`:
  - `platform_gallery_test.dart`: the whole file. `classic_screens_gallery_test.dart`: the whole `screens_gallery_test.dart`.
  - `classic_project_page_test.dart`, from `project_page_test.dart`: `Milan demo stays Android…`, `videoless featured project uses a wide cover frame…`, `poster and player share viewport bounds…`, `video controls still take clicks after the page scrolls`, `gallery keeps selection when crossing the phone breakpoint`, `previous and next follow order and wrap at both ends`, `card and gallery share a static Hero…`, `reduced motion has zero-duration routes and no Hero`, `gallery with $count videos at $width px`, `$slug fits $width px in $language throughout scroll`. Also `desktop media pins beside facts…` (`contact_band_test.dart`), `daily tasks page uses a phone frame at $width` (`round_two_projects_test.dart`) and `city labels and badge pairs share each phone row…` (`round_two_layout_test.dart`).
  - In `featured_depth_stack_test.dart`, `ProjectPage` → `ClassicProjectPage`.
  - The helper `bottom()` looks for `ProjectPage`. Give it an optional `Type page = ProjectPage`.
  - `poster and player share viewport bounds…`: change `expect(placeholders.length, 2)` to `1`. A failed video now shows the shared player's error card instead of a second placeholder. Every other line stays.
  - Do **not** bring `never more than two controllers`: the shared limit is now four and already has its test.

- [ ] **Step 7: Run the full suite.** Expected: `0 0`, analysis clean.

- [ ] **Step 8: Commit.** `git commit -m "Open each view's own details page"`

---

### Task 5: The "Change view" button

**Files:**
- Create: `lib/presentation/widgets/project_view_menu.dart`
- Modify: `lib/presentation/sections/featured_projects.dart`, `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb` and the generated files
- Test: create `test/presentation/project_view_menu_test.dart`

**Interfaces**
- Consumes: `AppScope.projectView`, `ProjectView`, the three view widgets.
- Produces: `const ProjectViewMenu({Key? key})`. Keys: `ValueKey('project-view-button')`, `ValueKey('project-view-${view.name}')`.

- [ ] **Step 1: Add the strings** and run `$F gen-l10n`.

| key | en | ar |
|---|---|---|
| `changeView` | Change view | تغيير طريقة العرض |
| `viewGrid` | Grid | شبكة |
| `viewStack` | Depth stack | بطاقات متراكبة |
| `viewWall` | Gallery wall | جدار المعرض |

- [ ] **Step 2: Write the failing tests**, starting from `view: ProjectView.grid` on `/`:
  - `choosing a view swaps the display and saves it`: scroll to the button, tap it, tap `project-view-stack`; expect one `DepthStackView`, no `ProjectGridView`, `prefs.getString('projectView') == 'stack'`, menu closed.
  - `the menu marks the current view`: with the menu open, exactly one `Icons.check_rounded`, inside `project-view-grid`, and that item's semantics are selected.
  - `the header stays in place when the display changes`: for every ordered pair of different views, the `dy` of `Featured Projects` before and after differs by at most 1.
  - `leaving the grid while its video runs is safe`: motion on, `FakeVideoPlatform`, a grid video visible; switch to `stack`; pump; `tester.takeException()` is null and no `ProjectVideoPlayer` is left.
  - `the menu works from the keyboard`: focus the button, Enter opens, arrow down moves, Enter selects, and after opening again Escape closes without a change.
  - `the header and menu fit $width px in $language`, for 375, 800 and 1440 in `en` and `ar`: no exception with the menu open, and the button and all three items are inside the screen.

- [ ] **Step 3: Run it.** Expected: does not compile, `ProjectViewMenu` is undefined.

- [ ] **Step 4: Build `ProjectViewMenu`.** A `MenuAnchor` (with `childFocusNode`, so focus returns to the button) around an `OutlinedButton.icon` with `Icons.dashboard_customize_outlined` and `changeView`. One `MenuItemButton` per `ProjectView.values`, wrapped in `Semantics(selected: …)`, with `Icons.check_rounded` as `leadingIcon` on the current one and an equal empty space on the others. It listens to the controller. No custom colours: the theme supplies them.

- [ ] **Step 5: Place it in the section header.** A full-width `Wrap` holds `SectionTitle` and `ProjectViewMenu`: `alignment: WrapAlignment.spaceBetween`, `crossAxisAlignment: WrapCrossAlignment.end`, spacing 16, runSpacing 12. On a phone the button drops below the title by itself.

- [ ] **Step 6: Run the full suite.** Expected: `0 0`, analysis clean.

- [ ] **Step 7: Commit.** `git commit -m "Add the Change view button"`

---

### Task 6: Check the real site

**Files:** fixes only, plus one learning in `.trail/learnings/`.

- [ ] **Step 1: Build and serve the release.** `flutter run` cannot seek videos, so never judge the player there.

```bash
$F build web --wasm --release
python tool/serve_web.py 8081      # open http://localhost:8081; stop it when done
```

- [ ] **Step 2: Check with real mouse clicks**, at 1440 and 375 px, in English and Arabic, light and dark:
  - The button opens the menu; each view appears at once; the header does not jump; a reload keeps the choice.
  - Each view opens its own details page; the address shows `/#/projects/<slug>`; reloading and pasting it in a private window work (the private window shows Classic).
  - On Classic **and** Studio Split: scroll down, then play, pause, drag the slider and use ±5 s; change the thumbnail and check that the large image changes.
  - Browser Back and Forward work. The console has no errors.

- [ ] **Step 3: Compare Grid and Classic with the live site**, https://mostafamahmoudali.github.io/portofolio-/, side by side at both widths. Allowed differences: the new button, the updated video controls, the error and buffering states. Anything else is a bug.

- [ ] **Step 4: Fix what you find**, each with a test that fails first. Run the full suite again. Commit.

- [ ] **Step 5: Save one learning** (`graft note`, or a file in `.trail/learnings/`) on what the merge silently dropped and why `go` replaced `push`. Commit it.

- [ ] **Step 6: Stop and report** to Mostafa: test counts, screenshots of the three views in both languages, every difference from the live site, and anything not checked. Do not push. Merging to `main` is Mostafa's decision, because it deploys.
