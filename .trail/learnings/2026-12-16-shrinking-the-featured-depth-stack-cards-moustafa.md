---
title: Shrinking the featured depth stack cards
author: Moustafa-Mahmoud9
date: 2026-12-16
branch: plan/depth-stack
cost: { minutes: 16, tokens: 221568 }
touches:
  - lib/presentation/sections/featured_projects.dart
  - test/presentation/enhancements_test.dart
  - lib/l10n/app_ar.arb
  - lib/l10n/app_en.arb
  - lib/l10n/app_localizations.dart
  - lib/l10n/app_localizations_ar.dart
  - lib/l10n/app_localizations_en.dart
  - lib/presentation/widgets/project_poster.dart
  - test/presentation/featured_depth_stack_test.dart
  - test/presentation/platform_gallery_test.dart
---

## Decided
Cards are 340x386 desktop, 280x356 tablet, 200x300 phone. The scrim is tied to the text block (48 px fade, then 90%), not to the card height, so it stays readable at any card size: worst case 4.67:1 light, 5.01:1 dark. Phone shows 2 tech chips, tablet 3, desktop 4.
## Tried and ruled out
Only shrinking the geometry. The text then fills more of the card and climbs out of a scrim measured in card height, so the title became unreadable on the phone in dark Arabic. A phone card of 290 px with three chips overflowed by 2 px in Arabic.
## Watch out
Tests catch overflow but not unreadable text over a capture. After any size change look at the phone in Arabic, dark theme.
