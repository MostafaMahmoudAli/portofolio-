# Execution Prompt — Featured Projects: Depth Stack Carousel (Option C)

> **What this is:** a self-contained prompt you can hand to an AI coding agent (or
> follow yourself) to implement the cinematic *Depth Stack* Featured Projects
> section in this Flutter Web portfolio.
>
> **Status of the code below:** the look — sizes, colours, spacing, fan angles —
> comes from the prototype at `prototype_featured/lib/variant_c.dart` and was
> checked against that code on 2026-12-15. The prototype was only captured at
> **1440 px, light theme, English**, and it has **known bugs you must not copy**
> (§4.1). Use the prototype for the look and this document as the contract: where
> they differ, this document wins and says why.

---

## PROMPT BEGINS

You are modifying a **Flutter Web** portfolio application at
`C:\Users\El3atty\portfolio` (package name `portfolio`, Flutter 3.41.9 stable,
Dart 3.11.5). Replace the current Featured Projects section with a cinematic
**3D Depth Stack carousel**. Work only inside this repository.

### 0. Read these first (do not skip)

Read them before writing any code — they define the vocabulary, constraints and
brand decisions you must not violate:

1. `lib/core/theme/app_colors.dart` — the palette and `AppPalette` extension.
2. `lib/core/theme/app_theme.dart` — `ThemeData` construction.
3. `lib/core/theme/app_text_styles.dart` — `SpaceGrotesk` headings, `Inter`
   body, `Tajawal` + `IBMPlexSansArabic` for Arabic.
4. `lib/core/models/project.dart` — the `Project` model (note `screens`,
   `videos`, `accentColor`, `cover`).
5. `lib/core/utils/breakpoints.dart` — `ScreenSize` (phone < 600, tablet
   600–1024, desktop > 1024).
6. `lib/presentation/sections/featured_projects.dart` — the section you are
   replacing. **Read it fully before deleting anything.**
7. `lib/presentation/pages/home_page.dart` — note how `FeaturedProjectsSection`
   is used **as a sliver** at line ~220.
8. `lib/presentation/widgets/` — `glass_card.dart`, `reveal_on_scroll.dart`,
   `aurora_background.dart`, `project_poster.dart`, `phone_frame.dart`,
   `section_title.dart`, `tech_chip.dart`.
9. `test/presentation/round_two_projects_test.dart` and
   `test/presentation/projects_sections_test.dart` — **tests here will break and
   must be updated** (see §9).
10. `.trail/learnings/2026-11-05-graphite-mint-palette-and-light-theme-moustafa.md`
    — a prior deliberate decision you are about to interact with. Honour it.
11. `prototype_featured/lib/variant_c.dart` — the visual reference for this
    section. Read §4.1 alongside it.

### 1. The design in one paragraph

A single centred **stage** holds a 3D stack of project cards. The active
project faces the viewer, sharp and full-size in the centre. The other
projects recede behind it in a **coverflow fan** — pushed back on Z, rotated
away around Y, scaled down and faded — so the eye lands on one project at a
time. Behind the stack, a soft **mint haze** drifts like stage fog. Navigation is a
row of **dots plus a counter** (`01 / 06`) and prev/next chevrons. The mood is
atmospheric and cinematic, but the surface stays **light, soft and
eye-friendly** — no black cards, no harsh contrast.

### 2. Hard constraints (these are not negotiable)

**C1 — Palette.** Use **graphite + mint only**. The hex values are:
`background #F3F4F1` (light) / `#15191A` (dark) · `text #23272A` / `#DCE1DD` ·
`mutedText #5F6763` / `#8E9691` · `accent #34D399` ·
`accentInk #0B6E4A` (light) / `#34D399` (dark) · `surface #E0FFFFFF` /
`#0DFFFFFF` · `surfaceBorder #2423272A` / `#1CFFFFFF` · `onAccent #15191A`.
Read them from `AppPalette.of(context)` — **do not hardcode hex**. Do **not**
use `project.accentColor` in the presentation layer: per-project accents were
deliberately retired (see the trail learning). Every card in the stack looks
the same; only the imagery differs.

**C2 — No showcase/preview on this page.** The home page shows **static poster
still only**. No `ProjectVideoPlayer`, no `ProjectMediaFrame`, no
`VideoPlatformPicker`, no screen-gallery, and no autoplaying video anywhere in
this section. The video and screens showcase already lives on the project
detail page (`lib/presentation/pages/project_page.dart` → `ProjectPlatformGallery`
+ `ScreensGallery` + additional videos). Leave that page alone. This also stops the
landing page from loading the four main walkthrough videos, about 62 MB on disk.

**C3 — It must remain a sliver.** `FeaturedProjectsSection` is inserted
directly into a `CustomScrollView` as a sliver. Keep it a sliver widget.
Build the stack with `SliverToBoxAdapter` / `SliverMainAxisGroup` and keep
lazy building so off-screen cards are never built.

**C4 — Accessibility is not optional.**
- `MediaQuery.disableAnimationsOf(context)` must disable the 3D rotation, the
  float loop, the haze loop and the transition. Under reduced motion the stack
  is flat and static, and navigation changes instantly.
- Every interactive element (chevrons, dots, cards) needs a real `Semantics`
  label and a visible mint focus ring.
- Minimum 44×44px touch targets. The prototype's chevrons (42px) and 8px dots are
  too small; §7 gives the sizes to use.
- Never rely on colour alone to signal the active card — the active card is
  also the only one at full opacity and 1.0 scale, and the counter/dots
  confirm it.

**C5 — RTL.** The site is bilingual (English + Arabic) and Arabic is RTL. All
directional layout must use `EdgeInsetsDirectional`, `AlignmentDirectional`,
`start`/`end` semantics and `Transform.translate` with signed offsets. The
coverflow direction must mirror correctly in Arabic — verify this explicitly. The
prototype does **not** mirror: `Transform.translate` and `rotateY` ignore text
direction, so multiply both by −1 under RTL (§4).

**C6 — Flutter Web performance.** Animate **only** `Transform` and `Opacity`.
Never animate `width`, `height`, `padding` or any layout property. Put
`RepaintBoundary` around the stage and around each card. In every
`AnimatedBuilder`, pass the static subtree via the `child:` parameter so it is
not rebuilt each tick. Use `FadeTransition`/`AnimatedOpacity` over raw
`Opacity` where a layer save would otherwise churn. Profile in release mode
before you call it done.

**C7 — No new dependencies.** Use only what `pubspec.yaml` already lists
(`flutter_animate`, `visibility_detector`, `go_router`, …). Do not add a
carousel, an animation, or a state package.

### 3. A critical asset discovery — read this before you lay anything out

`web/media/<slug>/cover.jpg` is **not landscape artwork**. Every one of them is
a **portrait phone-screen capture** of the actual app:

| file | pixels | ratio |
|---|---|---|
| `egypt-abroad/cover.jpg` | 635×1280 | 0.50 |
| `egypt-consulate-apps/cover.jpg` | 576×1280 | 0.45 |
| `remix/cover.jpg` | 282×1204 | 0.23 |
| `daily-tasks/cover.jpg` | 628×1280 | 0.49 |

Never put them in a **landscape** card. This design's card is upright but wider than
a phone (§4), so `BoxFit.cover` still crops the top and bottom: the desktop card shows
about 57% of the height of a 0.5-ratio cover. That crop is the look of the prototype
and it is intended — the card is an atmospheric close-up, and the whole capture is on
the detail page. `remix` (ratio 0.23) is cropped hardest, to about 27%: check it by
eye, and set an `alignment` for it if the visible part says nothing.

**Two featured projects have no media on disk.** `new-courier-app` and
`alkharj-business-guide` declare a cover and videos in `assets/data/projects.json`,
but `web/media/` has **no folder** for either — no `cover.jpg`, no video file. So
`cover` is non-null and the load **fails**: the fallback must come from the image's
`errorBuilder`, not only from a null check. Their cards must render a **designed
fallback**, not a broken image: the soft mint gradient field and ghosted initials of
the prototype's `TypeTile` (`prototype_featured/lib/widgets.dart:224-289`), so the
stack looks intentional. Leave out `TypeTile`'s own title here: the card already
prints the title, and in the prototype the two overlap. A card must never show an
empty grey box or a broken-image icon.

### 4. Layout and geometry

The stage is a `SizedBox` with a fixed height, 40 px below the section header:

```
stage height:  phone 520 · tablet 620 · desktop 660   (cards + 16 px + controls)
card width:    phone 300 · tablet 420 · desktop 520
card height:   stage height − 64                      (456 · 556 · 596)
spreadStep:    phone 130 · tablet 190 · desktop 230   (px between neighbours)
```

There is **no fixed aspect ratio**: the image fills the whole card. (A 0.5 ratio
would need a 1040 px tall card on desktop.)

Back to front:

1. The **haze**: two large soft radial blobs in `accent` at 16% and 10%,
   drifting on independent sine phases over an 18s loop. Painted with
   `CustomPaint` inside a `RepaintBoundary` — do **not** use `BackdropFilter`
   for this; it is expensive on Flutter Web. Centres and radii are in
   `_HazePainter` (`variant_c.dart:354-388`).
2. The **cards**, sorted by `depth` **descending**, so the focused card is painted
   last and is on top of every other card.
3. The **controls row**, 48 px high, in its own space under the cards.

The page background shows through behind the haze. There is no gradient field and no
vignette: the prototype has neither. The faint grain and corner glow in the
screenshot belong to the prototype's page shell, not to this section.

Cards are laid out with a `Stack` (alignment `center`) and each card is
transformed. `position` is the animated, fractional active index (§6):

```
rel      = i − position, wrapped into −count/2 … +count/2
depth    = |rel|
dir      = +1 in LTR, −1 in RTL
rotateY  = −rel × 13° × dir    (matrix rotation about Y)
scale    = 1 − depth × 0.08
opacity  = (1 − depth × 0.22) × clamp(3 − depth, 0, 1)
xOffset  = rel × spreadStep × dir
perspective: Matrix4 setEntry(3, 2, 0.0012)
```

`rel` wraps: if `rel > count/2` subtract `count`; if `rel < −count/2` add
`count`. Only render cards with `depth < 3`. At rest that is the focused card and two
on each side.

#### 4.1 Prototype bugs — do not copy

The first four are visible in `shots/C-depth-stack.png` or on the first tap.

| In `variant_c.dart` | What goes wrong | Do this instead |
|---|---|---|
| Cards are sorted by `rel`, not by depth (line 125) | The cards on the right are painted **over** the focused card and hide its text | Sort by `depth` descending |
| `_transition` runs, but `rel` is computed from the integer `_index` (lines 49–50, 117) | The stack **jumps**; nothing animates for the 620 ms | Drive `position` from the controller (§6) |
| Controls sit on top of the focused card (line 87) | Chevrons and dots cover the tech chips | Give the controls their own 48 px row |
| With 6 projects one card sits at `rel = +3` with nothing at −3 | The fan is lopsided, and that card would pop from one side to the other | The extra `clamp(3 − depth, 0, 1)` fades it out before it wraps |
| The haze multiplies its angle by 0.7 and 0.9 (lines 368–369) | The second blob jumps every 18 s when the loop restarts | Use whole-number multiples of the angle, with phase offsets |
| Translate and rotation ignore text direction | Arabic is not mirrored | Multiply both by `dir` |
| Reduced motion only stops the loops | The 3D rotation stays | Flat stack: `rotateY = 0` |

Apply the transform in this order — perspective, then rotateY, then scale:

```dart
Transform(
  transform: Matrix4.identity()
    ..setEntry(3, 2, 0.0012)
    ..rotateY(rotateY * math.pi / 180)
    ..scaleByDouble(scale, scale, 1, 1),
  alignment: Alignment.center,
  child: Opacity(opacity: opacity, child: card),
)
```

Note: use `scaleByDouble`, **not** the deprecated `scale` method, and do not
pass `alignment` twice.

### 5. What a card contains

Each card is the capture filling the card, with the text over its lower part:

- **Card.** Radius 22, clipped. Background white (light) / `#1A201F` (dark). No device
  bezel.
- **Capture.** Use `ProjectPoster` (it already resolves `Uri.base.resolve(path)` and
  has an `errorBuilder` fallback) with `BoxFit.cover`, filling the card.
- **Gradient scrim** in the **theme's own surface tone**, so the text keeps the
  normal text colours: transparent until 30% of the height, then to `#E6FFFFFF`
  (white at 90%) at the bottom in light theme, `#D90B0F0E` (near-black at 85%) in
  dark theme.
- **Text block**, 22 px padding, at the bottom start:
  - **Title** in `headlineSmall`, `height` 1.15, in `text`.
  - 6 px → **subtitle** in `bodySmall`, `mutedText`, max 2 lines, ellipsis.
  - 12 px → **tech chips**: up to 4 of `project.tech`, 6 px spacing, reusing
    `TechChip`.
  - Check the contrast over each real cover: the scrim is at its weakest behind the
    title. If a cover fails 4.5:1, start the scrim higher rather than adding a text
    shadow.
- The **active** card gets a 1.5px `accentInk` border; inactive cards get a
  1px `surfaceBorder` border.
- **Shadow**, `#1A23272A` light / `#40000000` dark: active `blur 50, spread 6,
  offset (0, 12)`; others `blur 24, spread 0, offset (0, 6)`.

**Tapping.** A tap on a **side** card brings it to the centre, as in the prototype. A
tap on the **active** card opens the project with the same route call the current
section uses (the prototype has no navigation). The active card's semantic label is
`l10n.openProject(title)`.

**Hero.** Today the landing card and the detail page share a `Hero` tagged
`project-{slug}`, and a test covers it (§9). Keep it on the **active** card's image
only, with a static poster as the flight shuttle and no `Hero` under reduced motion,
as `project_media_frame.dart` does now.

### 6. Motion

| Motion | Spec |
|---|---|
| Stack transition on next/prev/dot/side card | 620 ms, `Curves.easeOutCubic`, one `AnimationController` driving the fractional `position` of the whole stack |
| Active card idle float | ±4 px vertical, 6 s, `repeat(reverse: true)` |
| Haze drift | 18 s loop, two blobs on independent sine phases |
| Dot indicator | 260 ms; active dot expands to 26×8, inactive 8×8, colour `accentInk` vs `surfaceBorder` |
| Arrow hover | border tints toward `accentInk` |

Arrow hover is **not in the prototype**.

Implementation rules:
- A transition tweens `position` from the old index to the new one by the **shortest
  way round** (from 6 to 1 is one step forward), and every card's `rel` is recomputed
  from it each frame. The counter and the dots switch at the start. Input during a
  running transition is ignored, as in the prototype.
- **One** `AnimationController` for the transition and **one** for the idle
  float — do not create a controller per card.
- Read `MediaQuery.disableAnimationsOf(context)` inside
  `didChangeDependencies` (never in `initState` — the inherited widget is not
  available yet, and doing so throws). Under reduced motion: stop the float
  loop, stop the haze loop, set the transition duration to zero, and render the
  stack flat.
- Drive the haze with `CustomPaint` + `AnimatedBuilder` + `RepaintBoundary`.
- Never call `setState` from inside an `AnimationController` listener.

### 7. Controls

A centred row, 48 px high, 16 px below the cards. 20 px between the groups:

- **Prev chevron** — circular, hairline border (`text` at 28%), 22 px icon, 48px tap
  target, semantic label "Previous project". Its icon mirrors in Arabic.
- **Dots** — one per featured project; the active one is wider and mint. On tablet
  and desktop each dot is a button with a 44 px tap target around the 8 px mark. On a
  phone six such targets do not fit beside the chevrons, so there the dots are 14 px
  apart and **decorative**, excluded from semantics and focus.
- **Next chevron** — same as prev, label "Next project".
- **Counter** — `01 / 06`, zero-padded, `labelSmall`, letter-spaced, in
  `mutedText`.

The section header stays the existing `SectionTitle` with
`l10n.featuredProjects` and `l10n.eyebrowProjects` — reuse the existing
`SectionTitle` widget rather than writing a new one.

### 8. Localization

Add any new strings to **both** `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`
and regenerate with `flutter gen-l10n` (the project has `generate: true`).
Only one key is new: `projectPosition` (with `{current}` and `{total}`
placeholders), for the counter's semantic label. `previousProject`, `nextProject`
and `openProject(String title)` **already exist** — reuse them. Label a dot or a side
card with the project title alone, because tapping it does not open the project.

### 9. Tests you must update and add

**`test/presentation/round_two_projects_test.dart` currently asserts the old
bento layout** — it looks for a `GlassCard` ancestor of the "Daily Tasks"
title and asserts that card's width equals the full content width
(`1200` on desktop, `width − 48` below). The Depth Stack has no such card.
Rewrite that assertion for the new structure: assert the active card is
centred, that the counter reads `01 / 06`, and that the stage fits the
viewport without overflow at 375 / 800 / 1440 px.

**`test/presentation/projects_sections_test.dart:89-122`** (`'the featured projects
are a bento grid, mirrored in Arabic'`) also asserts the old grid. Replace it with
the mirrored fan: the second project is to the right of the first in English and to
its left in Arabic.

**`test/presentation/project_page_test.dart:566`** (`'card and gallery share a static
Hero; flight creates no controller'`) scrolls the home page to find the `remix`
card's Hero. Only the active card has one now, so bring `remix` to the centre first.

Add new widget tests covering:

1. The stage renders with all featured projects and no overflow at 375, 800 and
   1440 px.
2. Tapping the next chevron advances the counter and the active card.
3. Reduced motion (`MediaQuery.disableAnimationsOf` = true) renders the flat
   stack with no floating animation and no ticker leak.
4. Both `new-courier-app` and `alkharj-business-guide` render their designed
   fallback tile, not a broken image.
5. Arabic locale renders the stack mirrored and with no overflow.
6. Focus can reach the chevrons and (on tablet and desktop) the dots, and the
   focused control shows the mint ring.
7. The active card is painted above both neighbours: tapping its right half opens
   the active project, not the next one.
8. Halfway through a transition the cards are **between** their old and new places,
   so the stack really animates.
9. Going next from the last project moves one step, not five back.

The existing helper `helpers.pumpPage(tester, location: '/', width: w,
reducedMotion: true)` and `helpers.frames(tester)` in
`test/presentation/project_page_test.dart` are the established pattern — follow
it. Every other existing test must still pass.

### 10. Definition of done

- [ ] `flutter analyze` reports **no issues**.
- [ ] `flutter test` — **all tests pass**, including the updated ones in §9.
- [ ] None of the prototype bugs in §4.1 is present.
- [ ] `flutter build web --release` succeeds.
- [ ] Rendered and **visually inspected** at 1440×1000, 800×1000 and 375×800
      in **both** light and dark themes, in **both** English and Arabic.
- [ ] Confirmed by measurement: the landing page no longer loads any video
      (network panel shows no `.mp4` request), and the section's first paint
      shows no layout shift.
- [ ] The section is the only place with the cinematic treatment — About,
      Experience, Skills, Contact, More Projects and the nav bar are untouched
      and still read as the clean, consistent pages they are today.
- [ ] Release-mode performance profile shows no dropped frames while
      transitioning the stack.

### 11. Working style

- Match the surrounding code: the file uses `///` doc comments on every public
  widget explaining *why*, `final` fields, and small private widgets at the
  bottom of the file.
- Prefer implicit animations for simple state changes; reach for an explicit
  `AnimationController` only for sequencing, repetition or interruption.
- Reuse `AppPalette`, `SectionTitle`, `TechChip`, `ProjectPoster` and the
  existing breakpoints rather than re-creating them.
- When the work is done, record what you learned in
  `.trail/learnings/<date>-<topic>-moustafa.md` following the format of the
  existing files, and note anything you deliberately ruled out.

## PROMPT ENDS

---

## Reference material (not part of the prompt — for your eyes)

**Screenshots of the working prototype**

| file | what it shows |
|---|---|
| `prototype_featured/shots/C-depth-stack.png` | Option C at 1440px — the look, including the paint-order and controls bugs from §4.1 |
| `prototype_featured/shots/E-depth-gallery.png` | The Depth Gallery alternative (Option E) |
| `prototype_featured/shots/F-spotlight-showcase.png` | The Spotlight Showcase alternative (Option F) |
| `prototype_featured/shots/G-film-strip.png` | The Film Strip alternative (Option G) |
| `prototype_featured/shots/H-editorial-mosaic.png` | The Editorial Mosaic alternative (Option H) |

**Reference implementation:** `prototype_featured/lib/variant_c.dart` —
the cards, the haze painter and the controls. `prototype_featured/lib/widgets.dart`
holds the shared `PosterStill`, `TypeTile`, `SoftShadow` and `TechChip`.
`prototype_featured/lib/theme.dart` mirrors the real `AppPalette` and
`AppTextStyles` values.

**To see it live:**

```powershell
cd C:\Users\El3atty\portfolio\prototype_featured
powershell -ExecutionPolicy Bypass -File tool/setup_media.ps1
flutter run -d chrome
# then open http://localhost:<port>/?v=2  for Option C
```

The prototype is fully isolated — it shares no code with `lib/` in the real
app, and nothing in the real app has been modified by this work.
