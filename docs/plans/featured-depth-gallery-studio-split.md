# Execution Prompt — Featured Projects: Depth Gallery + Project Detail: Studio Split

> **What this is:** a self-contained prompt you can hand to an AI coding agent (or
> follow yourself) to replace two surfaces in this Flutter Web portfolio:
>
> 1. the **Featured Projects** landing section → the **Depth Gallery**
> 2. the **project detail page** → the **Studio Split**
>
> **Status of the code below:** every value, timing and geometry in this prompt was
> taken from **working, rendering prototypes** at `prototype_featured/lib/variant_e.dart`
> (Depth Gallery) and `prototype_featured/lib/variant_j.dart` (Studio Split). Both
> were built, rendered in a real browser and screenshot-verified at 1440 px. The
> screenshots are in `prototype_featured/shots/`:
>
> | file | what it shows |
> |---|---|
> | `prototype_featured/shots/E-depth-gallery.png` | the Depth Gallery landing section |
> | `prototype_featured/shots/J-studio-split.png` | the Studio Split detail page |
>
> The prototypes share **no code** with `lib/`. Use them as the visual reference and
> this document as the contract.
>
> **Branch:** work on a branch off `main`. Do not push until Mostafa has reviewed
> the rendered result.

---

## PROMPT BEGINS

You are modifying a Flutter Web portfolio application at
`C:\Users\El3atty\portfolio` (package `portfolio`, Flutter 3.41.x stable, Dart 3.11.x).
Replace the Featured Projects landing section and the project detail page with the
two designs specified below. Work only inside this repository.

### 0. Read these first (do not skip)

Read them before writing any code — they define the vocabulary, constraints and
brand decisions you must not violate:

1. `lib/core/theme/app_colors.dart` — the palette and the `AppPalette` extension.
2. `lib/core/theme/app_theme.dart` — `ThemeData` construction.
3. `lib/core/theme/app_text_styles.dart` — Space Grotesk / Tajawal headings, Inter /
   IBM Plex Sans Arabic body. Note the exact sizes: `displayLarge` 64, `headlineLarge` 32,
   `headlineMedium` 28, `headlineSmall` 24, `titleLarge` 20, `titleMedium` 16,
   `bodyLarge` 18, `bodyMedium` 16, `bodySmall` 14, `labelSmall` 12.
4. `lib/core/models/project.dart` — the `Project` model: `slug`, `title`, `subtitle`,
   `featured`, `order`, `accent`, `summary`, `bullets`, `tech`, `status`, `impact`,
   `cover`, `videos`, `additionalVideos`, `screens`, `links`. Note `impact` and
   `summary` are **different fields** and both exist.
5. `lib/core/models/project_screen.dart` — `ProjectScreen` already has an optional
   `caption` (`LocalizedText?`). No project currently sets one.
6. `lib/core/models/project_videos.dart` — `VideoPlatform { ios, android }`,
   `ProjectVideos.available` (ios + android only), `ProjectVideos.primary`,
   and `ProjectVideos.web` which is **excluded from `available`**.
7. `lib/core/utils/breakpoints.dart` — `ScreenSize` (phone < 600, tablet 600–1024,
   desktop > 1024).
8. `lib/presentation/sections/featured_projects.dart` — the section you are replacing.
   **Read it fully before deleting anything.** It is 328 lines and currently builds a
   bento grid of `GlassCard` tiles that mount live video players.
9. `lib/presentation/pages/project_page.dart` — the page you are replacing. 364 lines.
   Read it fully, including `_StickyColumns` at the bottom.
10. `lib/presentation/pages/home_page.dart` — `FeaturedProjectsSection` is inserted as
    a **sliver** at lines 220–222. Keep it a sliver.
11. `lib/presentation/widgets/` — `glass_card.dart`, `reveal_on_scroll.dart`,
    `section_title.dart`, `tech_chip.dart`, `phone_frame.dart`, `project_poster.dart`,
    `project_placeholder.dart`, `lazy_project_cover.dart`, `project_media_frame.dart`,
    `project_video_player.dart`, `project_video_controls.dart`,
    `project_platform_gallery.dart`, `screens_gallery.dart`, `screens_viewer.dart`,
    `landscape_project_frame.dart`, `store_badges.dart`, `video_platform_picker.dart`,
    `marked_text.dart`.
12. `lib/core/utils/bold_markers.dart` — the `**bold**` parser used by `MarkedText`.
13. `assets/data/projects.json` and `assets/data/profile.json` — the content source.
14. `test/presentation/projects_sections_test.dart`,
    `test/presentation/round_two_projects_test.dart`,
    `test/presentation/project_page_test.dart`,
    `test/presentation/palette_test.dart`,
    `test/core/palette_contrast_test.dart` — the tests that constrain this work (§9).
15. `.trail/learnings/2026-11-05-graphite-mint-palette-and-light-theme-moustafa.md` —
    a prior deliberate decision you are about to interact with. **Honour it.**
16. `.trail/learnings/2026-11-15-project-review-media-readiness-and-video-moustafa.md` —
    the known media and video-ownership problems this work must not worsen.
17. `prototype_featured/lib/variant_e.dart` and `prototype_featured/lib/variant_j.dart` —
    the working reference implementations of these two designs.

### 1. The two designs in one paragraph each

**Landing — Depth Gallery.** The Featured Projects section is no longer a grid of
cards. It is a **gallery wall**: one wide horizontal band per featured project,
stacked vertically. Each band holds a portrait app capture on a lit plate, and the
project's text sits beside it in the margin like a **museum wall label** — index
number, title, subtitle, summary, tech chips, status. The side **alternates** band
to band, giving the wall a rhythm. Behind the plate is a soft, blurred copy of the
same image so the edge of the capture feels like depth rather than a hard cut. The
surface stays light, soft and eye-friendly: near-white graphite with mint hairlines,
never black cards, never harsh contrast.

**Detail — Studio Split.** The project page becomes a **workspace**. A 360 px
column on the left holds the app itself: the portrait capture in a slim device bezel
sitting on a soft mint halo, with a **rail of thumbnails** underneath that swaps what
the device is showing. The right column carries the story: an *At a glance* card with
the summary and the numbers, *What I owned* as a numbered narrative, a collapsible
*Technical notes* accordion, the walkthrough player inline, a facts strip, three
related-work cards, and previous/next. On a phone the stage stacks above the story
and the rail becomes a horizontal strip.

The two pages are a pair: the landing wall shows the work, the detail workspace
lets you inspect it.

### 2. Hard constraints (these are not negotiable)

**C1 — Palette.** Use **graphite + mint only**. The values are:
`background #F3F4F1` (light) / `#15191A` (dark) · `text #23272A` / `#DCE1DD` ·
`mutedText #5F6763` / `#8E9691` · `accent #34D399` ·
`accentInk #0B6E4A` (light) / `#34D399` (dark) · `surface #E0FFFFFF` /
`#0DFFFFFF` · `surfaceBorder #2423272A` / `#1CFFFFFF` · `onAccent #15191A`.
Read them from `AppPalette.of(context)` — **do not hardcode hex**.
**Do not use `project.accentColor` in the new landing or detail surfaces.**
Per-project accents were deliberately retired (see the trail learning in §0.15).
The new plates, the device stage, the wall label and the facts strip are all
graphite + mint. (`ProjectPlaceholder.accent` still exists and is still fed the
project accent by `LazyProjectCover` in the *More Projects* section — leave that
path alone so `round_two_projects_test.dart` keeps passing.)

**C2 — The landing page shows poster stills only.** No `ProjectVideoPlayer`, no
`ProjectMediaFrame`, no `VideoPlatformPicker` and no autoplaying video anywhere in
the Featured Projects section. The video and screens showcase lives on the project
detail page. This also removes ~83 MB of video from the landing page.

**C3 — The landing section must remain a sliver.** `FeaturedProjectsSection` is
inserted directly into a `CustomScrollView`. Keep it a sliver widget and keep the
build lazy so off-screen plates are never built. Use `SliverToBoxAdapter` /
`SliverMainAxisGroup` / `SliverList.builder`.

**C4 — The detail page keeps its video.** The Studio Split page renders the
walkthrough inline with the existing `ProjectVideoPlayer` / `ProjectVideoControls`
machinery. Do not replace the player with a poster.

**C5 — Accessibility is not optional.**
- `MediaQuery.disableAnimationsOf(context)` must disable the plate settle, the
  parallax, the halo breathe and the accordion animation. Under reduced motion the
  plates are flat and fully opaque, and the accordion opens instantly.
- Every interactive element needs a real `Semantics` label and a visible mint focus
  ring.
- Minimum 44×44 px touch targets — the 46 px rail thumbs qualify, the chevrons do not.
- Never rely on colour alone: the active rail thumb is also the only one at full
  opacity and the only one with the thicker border.

**C6 — RTL.** The site is bilingual and Arabic is RTL. All directional layout must
use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end` and signed
`Transform.translate` offsets. **The alternating gallery must mirror in Arabic**:
the plate that is on the start side in English must be on the start side in Arabic,
so band 0's plate leads in both languages. Verify this explicitly.

**C7 — Flutter Web performance.** Animate only `Transform` and `Opacity`. Never
animate `width`, `height`, `padding` or any layout property. Put `RepaintBoundary`
around each plate and around the device stage. In every `AnimatedBuilder`, pass the
static subtree via `child:`. Read `MediaQuery.disableAnimationsOf(context)` inside
`didChangeDependencies`, never in `initState`. Never call `setState` from inside an
`AnimationController` listener.

**C8 — No new dependencies.** Use only what `pubspec.yaml` already lists. Do not add
a carousel, an animation or a state package.

### 3. A critical asset discovery — read this before you lay anything out

**Every cover is a PORTRAIT phone-screen capture**, not landscape artwork:

| file | pixels | ratio |
|---|---|---|
| `egypt-abroad/cover.jpg` | 635×1280 | 0.50 |
| `egypt-consulate-apps/cover.jpg` | 576×1280 | 0.45 |
| `remix/cover.jpg` | 282×1204 | 0.23 |
| `daily-tasks/cover.jpg` | 628×1280 | 0.49 |

Laying these out with `BoxFit.cover` in a landscape box crops them into
unrecognisable mush. **Present every capture in portrait framing** — the plate is a
portrait device, and the walkthrough player letterboxes the portrait capture on a
dark field rather than cropping it.

**Two featured projects have no media on disk.** `new-courier-app` and
`alkharj-business-guide` declare videos in `assets/data/projects.json`, but
`web/media/` has **no folder** for either — no cover, no poster, no video. Run
`node tool/check_media.mjs` to confirm the current state before you start (it
currently reports **39 of 54** referenced files ready; `profile.jpg` is missing
too). Their plate and their device stage must render a **designed fallback**, never
a broken image: a soft mint gradient field with the project title set large, and the
project initials ghosted behind it. The prototype calls this `TypeTile`
(`prototype_featured/lib/widgets.dart:224-289`) — port that treatment.

### 4. Landing section — Depth Gallery

**Structure.** Keep the existing `SliverPadding` (1200 px max content width) and the
existing `SectionTitle` header with `l10n.featuredProjects` and
`l10n.eyebrowProjects` — reuse the widget, do not write a new one. Below it, add
one muted intro line (`l10n.featuredProjectsIntro`, see §8). Then one **band** per
featured project, in `order` order, only for projects where `featured` is true
(there are 6).

**Band geometry (desktop / tablet).** A `Row` with `crossAxisAlignment:
CrossAxisAlignment.center`:

```
plate column : Expanded(flex: 7)
gutter       : 40 px between the two columns
label column : Expanded(flex: 4)
outer margin : 48 px on the side the label sits on
```

- Band 0, 2, 4 → plate on the **start** side, label on the end side.
- Band 1, 3, 5 → label on the start side, plate on the end side.
- The **plate** is the project's `cover` capture inside a slim device bezel:
  230 px wide on desktop, with ~7 px bezel padding, radius 26, a hairline border and
  a wide low-opacity shadow. The blurred copy of the same image sits behind it as a
  soft colour field, so the capture reads as depth rather than a cut-out.
- The **wall label** (see §4.1) is `mainAxisSize.min` and aligns to the start edge.

**Band geometry (phone).** A `Column`: the plate (210 px wide, centred) → 24 px →
the label. No side-by-side.

**Spacing.** 72 px between bands on desktop/tablet, 48 px on phone.

**4.1 — The wall label.** In this order:

1. A 28 × 2 px mint (`accentInk`) rule, then 12 px, then the **index** — the
   project's position as a zero-padded two-digit number (`01`…`06`) in
   `labelSmall` at `accentInk`, `letterSpacing` 1.6.
2. 18 px → **title** in `headlineMedium`, `height` 1.1.
3. 10 px → **subtitle** in `bodyMedium`, `mutedText`.
4. 16 px → **summary** in `bodySmall`, `height` 1.6.
5. 18 px → **tech chips**: at most four of `project.tech`, reusing `TechChip`.
6. 18 px → **status**, uppercased, in `labelSmall` at 11 px, `accentInk` at 0.85
   alpha, `letterSpacing` 1.2. Omit the row when `project.status` is null.

The whole band is a tap target that navigates to `/projects/{slug}` — the plate is
the affordance, so wrap the band in a `Semantics` button with the existing
`l10n.openProject` label (it already takes a `{title}` placeholder). Keep the
existing `Details` text button as well, but style it as the quiet link it is now.

**4.2 — Motion.** The band settles as it crosses the middle of the viewport.
For each band, compute `progress` in `0…1` where `0` is just entering from the
bottom and `1` is fully past the top, then:

```
settle      = Curves.easeOutCubic.transform(((progress - 0.15) / 0.45).clamp(0, 1))
opacity     = 0.25 + settle * 0.75        (clamped 0…1)
rowOffset   = (1 - settle) * 28           (vertical, Transform.translate)
plateOffset = (0.5 - progress) * 40       (vertical parallax, the plate drifts more)
labelOffset = (0.5 - progress) * 16       (the label drifts less: it reads as fixed)
```

Under reduced motion, pin `progress` to `0.5` so every band is at opacity 1.0 with
no parallax.

**4.3 — How to compute `progress`.** Two options, pick one and be consistent:
- `RevealOnScroll` already exists and reveals once on first visibility. It is a
  one-shot fade, not a continuous parallax, so it cannot drive the parallax above.
  For the parallax, read the scroll offset and each band's `RenderBox` position —
  the prototype uses `viewportProgress()` in
  `prototype_featured/lib/widgets.dart:442-449`. Port that helper into
  `lib/presentation/widgets/` as a private utility inside the section, and drive it
  from a `NotificationListener<ScrollMetricsNotification>` or a `ScrollController`
  listener registered by the section.
- Keep the update cheap: only `setState` when a band's progress moves more than
  0.004, and only build the bands that are near the viewport.

### 5 — Landing motion summary

One continuous settle + parallax per band, driven by
scroll position. No idle timers, no looping animation. The only idle animation in
the portfolio remains the hero's mint circle.

### 6. Detail page — Studio Split

**Structure (desktop).** A `Row`:

```
stage column : SizedBox(width: 360)
gutter       : 48 px
narrative    : Expanded
```

**Structure (phone).** A `Column`: the stage → 20 px → the rail → 28 px → the
narrative. No side-by-side.

**6.1 — The device stage.** A rounded container (radius 20, padding 34 px
vertically, background `#EDEFE9` light / `#141817` dark) holding, centred:

- a **mint halo**: a radial gradient in `accent` from `0.20 + t * 0.10` alpha at
  the centre to 0 at the edge, where `t` is the breathe animation value. Padding
  18 px around the device.
- the **device**: 244 px wide, ~7 px bezel padding, radius 26, white bezel in light
  theme, a hairline border, and a wide low-opacity shadow (`offset (0, 14)`,
  `blur 34`, `spread -10`). Inside, the portrait capture at `AspectRatio(0.5)`,
  clipped to radius 20.

The stage shows **one frame at a time**, chosen by the rail. The frame list is
`[cover, ...screens]` — the cover first, then the real in-app screenshots.

**6.2 — The rail.** A horizontal row beneath the stage, 16 px below it. Each
thumbnail is 46 × 46, radius 11, clipped to radius 9, with a 1 px `surfaceBorder`
border; the **selected** thumb has a 1.6 px `accentInk` border and is the only one
at full opacity. Gap 10 px. Tapping a thumb swaps the stage image with a 240 ms
cross-fade + short slide. Every thumb is a semantic button labelled with the screen
number (new key, §8).

**6.3 — The narrative column**, in this order:

1. **Title** in `headlineLarge` at 36 px.
2. 10 px → **subtitle** in `titleMedium` at 17 px, `mutedText`.
3. 18 px → **tech chips** (all of `project.tech`), reusing `TechChip`.
4. 24 px → **At a glance** card: radius 16, 1 px `surfaceBorder`, background white
   at 0.6 (light) / white at 8 % (dark), padding 20. Inside: a `SectionLabel`-style
   eyebrow reading *At a glance* (accentInk rule + uppercase label), 16 px, the
   **summary** in `bodyLarge` at 16 px (`height` 1.6), 18 px, then the **stats** row
   — four items, each 150 px wide: the value in `displayLarge` at 40 px, 8 px, the
   label uppercased in `labelSmall` at 11 px with `letterSpacing` 1.2.
5. 32 px → **What I owned**: eyebrow + numbered narrative. Each row is a 48 px
   column holding the zero-padded index (`01`…`04`) in `accentInk`, 12 px, then the
   bullet in `bodyLarge` at 16 px (`height` 1.55). 26 px between rows.
6. 32 px → **Technical notes** accordion: radius 16, 1 px `surfaceBorder`. The
   header row (padding 18) holds the title and a chevron that rotates 0 → 0.5
   turns over 240 ms. The body animates open with `AnimatedSize` over 280 ms on
   `Curves.easeOutCubic` and holds one entry per note: the note title in
   `accentInk` at 14 px, 4 px, the note body in `mutedText` at 14 px (`height` 1.5).
7. 32 px → **Walkthrough** eyebrow + the player (see §6.4).
8. 32 px → **facts strip** (see §6.5).
9. 32 px → **related work**: three sibling project cards, radius 16, 1 px
   `surfaceBorder`, padding 16, a 150 px tall cover (radius 10) — the designed
   fallback tile when the sibling has no media — 14 px, the title in
   `titleMedium` at 15 px, 4 px, the subtitle in `bodySmall` at 12 px (max 2 lines).
10. 24 px → **previous / next**: two bordered cards (radius 14, padding 16) with
    the label uppercased at 10 px `letterSpacing` 1.2 in `mutedText`, the project
    title in `titleMedium` at 15 px, and a directional arrow at the outer edge.

**6.4 — The walkthrough player.** Keep the existing `ProjectVideoPlayer` and
`ProjectVideoControls` — do not build a new player. What changes is the **frame**:
the poster is a portrait capture, so render it inside a player chrome (radius 16,
background `#23272A`, padding 10) as a 16:10 panel where the portrait capture is
**letterboxed on a dark field** (`BoxFit.contain` over `#141918`), with the play
affordance and the scrubber beneath it. Do not crop the capture to fill 16:10.
Under reduced motion, the existing player already disables autoplay — keep that
behaviour.

**6.5 — The facts strip.** A row separated by 1 px `surfaceBorder` rules top and
bottom, padding 18 px vertically, with 1 px vertical dividers between columns and
18 px of column padding. Each column: the **label** uppercased in `labelSmall` at
11 px with `letterSpacing` 1.1 in `mutedText`, 6 px, then the **value** in
`titleMedium` at 15 px (`height` 1.3). The facts are per-project data — add them to
`assets/data/projects.json` (§7).

### 7 — Detail motion summary

One `AnimationController` for the halo breathe
(6 s, `repeat(reverse: true)`, started in `didChangeDependencies` only when motion
is allowed), one `AnimatedSize` for the accordion, one cross-fade for the rail
swap. No other timers.

### 8. Data and localization changes

**8.1 — `assets/data/projects.json`.** Add to every **featured** project:

- `facts`: an array of `{ "en": { "label": "…", "value": "…" }, "ar": { … } }`
  objects — five entries for most projects (Role, Team, Platforms, Status, Period).
- `stats`: an array of `{ "en": { "value": "23", "label": "modules" }, "ar": { … } }`
  objects — up to four.
- `notes`: an array of `{ "en": { "title": "…", "body": "…" }, "ar": { … } }`
  objects — the Technical-notes entries, three or four per project.

Add `caption` to the existing `screens` entries so the gallery lightbox stops
showing an empty caption. The model already supports it
(`lib/core/models/project_screen.dart:5`); no project sets one today.

**8.2 — The models.** Extend `Project` with `facts`, `stats` and `notes` lists and
parse them in `Project.fromJson` the way `bullets` are parsed. Add a small
`LocalizedPair` (or equivalent) value type for a label/value pair in both
languages. `ProjectScreen.caption` already exists — use it.

**8.3 — Localization.** Add these keys to **both** `lib/l10n/app_en.arb` and
`lib/l10n/app_ar.arb`, then run `flutter gen-l10n` (the project has `generate: true`):

| key | English | Arabic |
|---|---|---|
| `featuredProjectsIntro` | "Selected work, presented like plates in a gallery." | … |
| `atAGlance` | "At a glance" | … |
| `whatIOwned` | "What I owned" | … |
| `technicalNotes` | "Technical notes" | … |
| `walkthrough` | "Walkthrough" | … |
| `relatedWork` | "Related work" | … |
| `showScreen` | "Show screen {number}" | … |
| `expandNotes` / `collapseNotes` | "Expand technical notes" / "Collapse technical notes" | … |

Existing keys you should reuse rather than duplicate: `featuredProjects`,
`eyebrowProjects`, `details`, `openProject` (takes `{title}`), `previousProject`,
`nextProject`, `screens`, `screenshotOf`, `platformIos`, `platformAndroid`.

### 9. Correctness fixes that ship with this work

These are real defects in the current code, not taste calls. Fix them as part of
this change so the new pages do not inherit them.

1. **Route-gate `LandscapeProjectFrame`.** It mounts a video player **without** the
   settled-route guard that `ProjectMediaFrame` has, and the home page stays mounted
   under project routes — so both can own a player for the same URL. See
   `.trail/learnings/2026-11-15-project-review-media-readiness-and-video-moustafa.md`.
   Apply the same settled-route `AnimatedBuilder` pattern used in
   `project_media_frame.dart:39-50`, and factor the duplicated logic out of both
   files into one helper.
2. **The video controller cap of 2** (`project_video_player.dart:15`) silently
   reverts videos to posters on a page with two platforms plus additional videos.
   Raise the cap, or surface a labelled poster when the cap is hit.
3. **No buffering state.** A player that is buffering looks identical to a player
   that is idle. Add a buffering indicator, and make the error state a designed
   card rather than the generic placeholder.
4. **No `cacheWidth` on any network image** — every `Image.network` decodes at full
   resolution. Add `cacheWidth` sized to the rendered box (× device pixel ratio) at
   all five sites: `project_poster.dart:17`, `screens_gallery.dart:150`,
   `screens_viewer.dart:195`, `project_video_player.dart:224` and
   `profile_photo.dart:94`.
5. **`additionalVideos` ignores `web`.** `project_page.dart` iterates
   `videos.available`, and `available` excludes `ProjectVideos.web`, so a web
   recording renders nothing. Handle the `web` entry explicitly.
6. **Bullets bypass `MarkedText`.** `project_page.dart:128` renders bullets with
   plain `Text`, so the `**bold**` markers used in `profile.json` would print
   literally if they appeared in a project bullet. Route bullets through
   `MarkedText` so emphasis renders consistently with the experience section.
7. **Previous / next replace the route stack.** They use `context.go`, so browser
   Back from a next-project hop returns to the home page instead of the project
   you came from. Use `context.push` for the previous/next navigation so the
   history behaves.
8. **Media.** Either supply the missing files, or make every surface degrade
   gracefully. At minimum the two media-less featured projects need the designed
   fallback tile (§3), and `profile.jpg` must exist.

### 10. Tests

**10.1 — Tests that break and must be rewritten.**

| file | test | what it asserts today | what it must assert instead |
|---|---|---|---|
| `test/presentation/projects_sections_test.dart:89-122` | `'the featured projects are a bento grid, mirrored in Arabic'` | ≥5 `PhoneFrame`s; the first card is wider than the second; tiles 2 and 3 share a row; they sit in two columns | 6 plates; **every band is the same width**; consecutive bands **alternate sides**; in Arabic the plate still leads on the start side |
| `test/presentation/round_two_projects_test.dart:28-54` | `'last bento tile fills its row at $width'` | the `GlassCard` ancestor of the "Daily Tasks" title is 1200 px wide (or `width - 48`) | the Depth Gallery band containing "Daily Tasks" spans the content width; there is **no** `GlassCard` ancestor |
| `test/presentation/project_page_test.dart:398-416` | `'videoless featured project uses a wide cover frame for $cover'` | a `LandscapeProjectFrame` is present on the detail page | the Studio Split **device stage** is present and shows the cover; there is no `LandscapeProjectFrame` |

**10.2 — Tests to update in place.**

- `test/presentation/project_page_test.dart:175-209` (`'Milan demo stays Android with
  no duplicate Hero'`) — it looks for a `ProjectMediaFrame` for the additional
  Milan recording. Keep the recording, keep it Android, and keep the duplicate-Hero
  assertion; only the surrounding layout moved.
- `test/presentation/project_page_test.dart:418-475` (`'poster and player share
  viewport bounds and neutral placeholder'`) — it asserts the placeholder tint is
  `accentInk` at 0.08 with a 0.30 border. The new surfaces must keep that
  neutral treatment.
- `test/presentation/round_two_projects_test.dart:56-69` (`'daily tasks page uses a
  phone frame'`) — it expects a `PhoneFrame` and no `LandscapeProjectFrame`. The
  Studio Split stage must still use a phone frame, so this should keep passing.

**10.3 — Tests to add.**

1. The landing section renders 6 plates with no overflow at 375, 800 and 1440 px.
2. Consecutive bands alternate sides, and the alternation **mirrors** in Arabic.
3. Reduced motion renders every band at full opacity with no parallax, and the
   ticker/animations do not leak.
4. `new-courier-app` and `alkharj-business-guide` render the designed fallback
   tile, not a broken image, on **both** the landing plate and the detail stage.
5. The detail page's rail swaps the device image, and the selected thumb is the
   only one with the accent border.
6. The Technical-notes accordion opens and closes, and is open instantly under
   reduced motion.
7. The walkthrough player letterboxes the portrait capture — it must not crop it.
8. Focus can reach the rail thumbs and the accordion header, and the focused
   control shows the mint ring.
9. The facts strip and the stats row read the new data fields, in both languages.

Use the established helpers in `test/presentation/project_page_test.dart`:
`helpers.pumpPage(tester, location: '/', width: w, reducedMotion: true)` and
`helpers.frames(tester)`. A `MaterialApp` reused across palette cases needs
`themeAnimationDuration: Duration.zero` or fixed frames before reading its new
colours.

### 11. Definition of done

- [ ] `flutter analyze` reports **no issues**.
- [ ] `flutter test` — **all tests pass**, including the rewritten ones in §10.1.
- [ ] `flutter build web --wasm --release` succeeds.
- [ ] Rendered and **visually inspected** at 1440×1000, 800×1000 and 375×800 in
      **both light and dark themes**, in **both English and Arabic**.
- [ ] The landing page no longer loads any video (network panel shows no `.mp4`
      request from the home page), and the section's first paint shows no layout
      shift.
- [ ] Every new surface is graphite + mint; no `project.accentColor` appears in
      the new landing or detail code.
- [ ] The Arabic layout mirrors correctly: the gallery alternates on the start
      side, and the device stage keeps its rail on the same side in both languages.
- [ ] `node tool/check_media.mjs` output is recorded in the summary, and any
      remaining missing files are listed as an open item — not silently ignored.
- [ ] The eight fixes in §9 are done, or each one you skipped is written down as
      an explicit open item with the reason.
- [ ] Release-mode performance profile shows no dropped frames while scrolling the
      gallery or opening the accordion.
- [ ] The rest of the site — About, Experience, Skills, Contact, More Projects and
      the nav bar — is untouched and still reads as the consistent pages they are
      today.

### 12. Working style

- Match the surrounding code: `///` doc comments on every public widget explaining
  *why*, `final` fields, small private widgets at the bottom of the file.
- Prefer implicit animations for simple state changes; reach for an explicit
  `AnimationController` only for sequencing, repetition or interruption.
- Reuse `AppPalette`, `SectionTitle`, `TechChip`, `ProjectPoster`,
  `RevealOnScroll`, `PhoneFrame`, `StoreBadges` and the existing breakpoints rather
  than re-creating them.
- When the work is done, record what you learned in
  `.trail/learnings/<date>-<topic>-moustafa.md` following the format of the existing
  files, and note anything you deliberately ruled out.
- Report honestly. If a media file is still missing, or a screenshot does not match
  the reference, say so in the summary instead of describing the work as finished.

---

## PROMPT ENDS

---

## Reference material (not part of the prompt — for your eyes)

**Screenshots of the working prototypes**

| file | what it shows |
|---|---|
| `prototype_featured/shots/E-depth-gallery.png` | the Depth Gallery landing section, 1440 px |
| `prototype_featured/shots/J-studio-split.png` | the Studio Split detail page, 1440 px |

**Reference implementations:**
- `prototype_featured/lib/variant_e.dart` — the Depth Gallery.
- `prototype_featured/lib/variant_j.dart` — the Studio Split.
- `prototype_featured/lib/detail_widgets.dart` — the shared detail-page kit
  (facts strip, stats row, numbered narrative, player panel, screens reel,
  related work, previous/next) written for this prompt.
- `prototype_featured/lib/widgets.dart` — the shared haze painter, `StagedShot`,
  `TypeTile` (the designed fallback for a project with no media), the device
  frames and the portrait-aware image handling.
- `prototype_featured/lib/theme.dart` — mirrors the real `AppPalette` and
  `AppTextStyles` values exactly.

**To see it live:**

```powershell
cd C:\Users\El3atty\portfolio\prototype_featured
flutter run -d chrome
# then open http://localhost:<port>/?v=4   for E · Depth Gallery
# and              http://localhost:<port>/?v=9   for J · Studio Split
```

The prototype is fully isolated — it shares no code with `lib/`, and nothing in the
real app is modified by it.
