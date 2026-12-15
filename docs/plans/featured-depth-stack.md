# Execution Prompt — Featured Projects: Depth Stack Carousel (Option C)

> **What this is:** a self-contained prompt you can hand to an AI coding agent (or
> follow yourself) to implement the cinematic *Depth Stack* Featured Projects
> section in this Flutter Web portfolio.
>
> **Status of the code below:** every value, timing, and geometry in this prompt
> was taken from a **working, rendering prototype** at
> `prototype_featured/lib/variant_c.dart`. It is not a sketch — it runs, it
> animates, and it was screenshot-verified at 1440px. Use the prototype as the
> visual reference and this document as the contract.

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
9. `test/presentation/round_two_projects_test.dart` — **this test will break and
   must be updated** (see §8).
10. `.trail/learnings/2026-11-05-graphite-mint-palette-and-light-theme-moustafa.md`
    — a prior deliberate decision you are about to interact with. Honour it.
11. `prototype_featured/lib/variant_c.dart` — the working reference
    implementation of this exact section.

### 1. The design in one paragraph

A single centred **stage** holds a 3D stack of project cards. The active
project faces the viewer, sharp and full-size in the centre. The other
projects recede behind it in a **coverflow fan** — pushed back on Z, rotated
away around Y, scaled down and faded — so the eye lands on one project at a
time. Behind the stack, a soft **mint haze** drifts like stage fog, with a
gentle vignette and fine film grain over the whole section. Navigation is a row
of **dots plus a counter** (`01 / 06`) and prev/next chevrons. The mood is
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
+ `ScreensGallery` + additional videos). Leave that page alone. This also
removes ~83 MB of video from the landing page.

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
- Minimum 44×44px touch targets.
- Never rely on colour alone to signal the active card — the active card is
  also the only one at full opacity and 1.0 scale, and the counter/dots
  confirm it.

**C5 — RTL.** The site is bilingual (English + Arabic) and Arabic is RTL. All
directional layout must use `EdgeInsetsDirectional`, `AlignmentDirectional`,
`start`/`end` semantics and `Transform.translate` with signed offsets. The
coverflow direction must mirror correctly in Arabic — verify this explicitly.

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

Laying these out with `BoxFit.cover` in a landscape card crops them into
unrecognisable mush. **Present each capture in portrait framing** — either as
the raw portrait image, or inside a slim device bezel (see §5). The real
in-app screenshots under `web/media/<slug>/screens/*.jpg` are also portrait and
can be used the same way.

**Two featured projects have no media on disk.** `new-courier-app` and
`alkharj-business-guide` declare videos in `assets/data/projects.json`, but
`web/media/` has **no folder** for either — no `cover.jpg`, no video file. Their
cards must render a **designed fallback**, not a broken image: a soft mint
gradient field with the project title set large (the `TypeTile` treatment in
the prototype), so the stack looks intentional. A card must never show an
empty grey box or a broken-image icon.

### 4. Layout and geometry

The stage is a `SizedBox` with a fixed height, containing a `Stack`:

```
stage height:  phone 520 · tablet 620 · desktop 660
card width:    phone 300 · tablet 420 · desktop 520
spreadStep:    phone 130 · tablet 190 · desktop 230   (px between neighbours)
```

Stack children, back to front:

1. A **gradient field** behind the cards — light theme
   `#F1F4EF → #E9EDE7`, dark theme `#1A2220 → #111716`. Never pure black.
2. The **haze**: two large soft radial blobs in `accent` at 16% and 10%,
   drifting on independent sine phases over an 18s loop. Painted with
   `CustomPaint` inside a `RepaintBoundary` — do **not** use `BackdropFilter`
   for this; it is expensive on Flutter Web.
3. The **cards**, painted back-to-front so the focused card is painted last.
4. A **vignette** at 18% strength — radial, black at the edges only.
5. The **controls row**, pinned to the bottom of the stage.

Cards are laid out with a `Stack` (alignment `center`) and each card is
transformed:

```
rel      = wrapped distance from the active index, in card units (−3 … +3)
rotateY  = −rel × 13°          (matrix rotation about Y)
scale    = 1 − depth × 0.08
opacity  = 1 − depth × 0.22    (clamped 0…1)
xOffset  = rel × spreadStep
perspective: Matrix4 setEntry(3, 2, 0.0012)
```

`rel` wraps: if `rel > count/2` subtract `count`; if `rel < −count/2` add
`count`. Only render cards with `|rel| ≤ 3`.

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

Each card is a portrait capture with a text panel:

- **Portrait capture.** Use `ProjectPoster` (it already resolves
  `Uri.base.resolve(path)` and has an `errorBuilder` fallback) with
  `BoxFit.cover` inside an `AspectRatio(0.5)`. For the framed look, wrap it
  in a device bezel: a `Container` with ~7px padding, radius 26, white/light
  bezel colour, a hairline border and a wide low-opacity shadow, with the
  image clipped to radius 20 inside.
- **Gradient scrim** over the lower part of the capture so type stays legible
  — transparent at the top, ~66% black at the bottom, stopping at 50%.
- **Title** in `titleLarge`, white, with a soft shadow.
- **Subtitle** in `bodySmall`, white at 82%, max 2 lines.
- **Tech chips**: up to 4 of `project.tech`, as small translucent pills
  (white @ 16%, radius 999, 11px text) — or reuse the existing `TechChip`
  widget if it fits the visual weight.
- The **active** card gets a 1.5px `accentInk` border; inactive cards get a
  1px `surfaceBorder` border.

Cards are clickable and navigate to the project: `context.go('/projects/${project.slug}')`
(go_router is already the navigation layer).

### 6. Motion

| Motion | Spec |
|---|---|
| Stack transition on next/prev/dot | 620 ms, `Curves.easeOutCubic`, one `AnimationController` driving the whole stack |
| Active card idle float | ±4 px vertical, 6 s, `repeat(reverse: true)` |
| Haze drift | 18 s loop, two blobs on independent sine phases |
| Dot indicator | 260 ms; active dot expands to 26×8, inactive 8×8, colour `accentInk` vs `surfaceBorder` |
| Arrow hover | border tints toward `accentInk` |

Implementation rules:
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

A row pinned to the bottom of the stage, centred:

- **Prev chevron** — circular, hairline border, 48px tap target, semantic label
  "Previous project".
- **Dots** — one per featured project; the active one is wider and mint.
- **Next chevron** — same as prev, label "Next project".
- **Counter** — `01 / 06`, zero-padded, `labelSmall`, letter-spaced, in
  `mutedText`.

The section header stays the existing `SectionTitle` with
`l10n.featuredProjects` and `l10n.eyebrowProjects` — reuse the existing
`SectionTitle` widget rather than writing a new one.

### 8. Localization

Add any new strings to **both** `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`
and regenerate with `flutter gen-l10n` (the project has `generate: true`).
Suggested keys: `previousProject`, `nextProject`, `projectPosition` (with
`{current}` and `{total}` placeholders). Reuse the existing
`openProject(String title)` key for the card semantics label — do not
duplicate it.

### 9. Tests you must update and add

**`test/presentation/round_two_projects_test.dart` currently asserts the old
bento layout** — it looks for a `GlassCard` ancestor of the "Daily Tasks"
title and asserts that card's width equals the full content width
(`1200` on desktop, `width − 48` below). The Depth Stack has no such card.
Rewrite that assertion for the new structure: assert the active card is
centred, that the counter reads `01 / 06`, and that the stage fits the
viewport without overflow at 375 / 800 / 1440 px.

Add new widget tests covering:

1. The stage renders with all featured projects and no overflow at 375, 800 and
   1440 px.
2. Tapping the next chevron advances the counter and the active card.
3. Reduced motion (`MediaQuery.disableAnimationsOf` = true) renders the flat
   stack with no floating animation and no ticker leak.
4. Both `new-courier-app` and `alkharj-business-guide` render their designed
   fallback tile, not a broken image.
5. Arabic locale renders the stack mirrored and with no overflow.
6. Focus can reach the chevrons and dots, and the focused control shows the
   mint ring.

The existing helper `helpers.pumpPage(tester, location: '/', width: w,
reducedMotion: true)` and `helpers.frames(tester)` in
`test/presentation/project_page_test.dart` are the established pattern — follow
it. All 162 existing tests must still pass.

### 10. Definition of done

- [ ] `flutter analyze` reports **no issues**.
- [ ] `flutter test` — **all tests pass**, including the updated
      `round_two_projects_test.dart`.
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
| `prototype_featured/shots/C-depth-stack.png` | Option C at 1440px — the finished look |
| `prototype_featured/shots/E-depth-gallery.png` | The Depth Gallery alternative (Option E) |
| `prototype_featured/shots/F-spotlight-showcase.png` | The Spotlight Showcase alternative (Option F) |
| `prototype_featured/shots/G-film-strip.png` | The Film Strip alternative (Option G) |
| `prototype_featured/shots/H-editorial-mosaic.png` | The Editorial Mosaic alternative (Option H) |

**Reference implementation:** `prototype_featured/lib/variant_c.dart` —
this is the code the prompt describes. `prototype_featured/lib/widgets.dart`
holds the shared haze painter, vignette, `StagedShot` and the portrait-aware
image handling. `prototype_featured/lib/theme.dart` mirrors the real
`AppPalette` and `AppTextStyles` values exactly.

**To see it live:**

```powershell
cd C:\Users\El3atty\portfolio\prototype_featured
flutter run -d chrome
# then open http://localhost:<port>/?v=2  for Option C
```

The prototype is fully isolated — it shares no code with `lib/` in the real
app, and nothing in the real app has been modified by this work.
