# featured_prototype — cinematic "Featured Projects" directions

A standalone Flutter Web app that prototypes the cinematic redesign of the
portfolio's Featured Projects section, plus the project-detail page directions.
It is isolated from the real app: nothing under the main `lib/` is modified.

## Setup

```powershell
flutter pub get
powershell -ExecutionPolicy Bypass -File tool/setup_media.ps1   # links the real posters
flutter run -d chrome
```

`tool/setup_media.ps1` creates a directory junction from
`prototype_featured/web/media` to the main app's `web/media`, so the prototype
shows the real screenshots without copying ~100 MB of images. The junction is
machine-local and git-ignored; run the script again after a fresh clone.

## Run the tests

```powershell
flutter analyze
flutter test
```

## Variant switcher

The sticky bar at the top switches between directions:

| Group | Query | Directions |
| --- | --- | --- |
| Landing | `?v=0` … `?v=7` | A Spotlight Bento · B Editorial Filmstrip · C Depth Stack · D Scrollytelling · E Depth Gallery · F Spotlight Showcase · G Film Strip · H Editorial Mosaic |
| Detail | `?v=8` … `?v=11` | I Editorial Case Study · J Studio Split · K Cinematic Showcase · L Segmented Deep Dive |

`?capture=1` opens every scroll-driven fade, so a still screenshot shows the
whole design instead of only the part that has scrolled into view.

## Reference

`docs/plans/featured-depth-stack.md` is the execution prompt for the direction
that was chosen — **Option C, Depth Stack** — written against the real app's
files. `lib/variant_c.dart` is its reference implementation.
