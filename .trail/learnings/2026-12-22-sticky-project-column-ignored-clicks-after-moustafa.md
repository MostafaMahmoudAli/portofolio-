---
title: Sticky project column ignored clicks after scrolling
author: Moustafa-Mahmoud9
date: 2026-12-22
branch: plan/depth-gallery-studio-split
cost: { minutes: 26, tokens: 112619 }
---

## Decided
_StickyColumns paints the media column lower with Transform.translate as the page scrolls. The transform must be the Row's direct child, with the fixed-width SizedBox inside it.
## Tried and ruled out
The thumbnail selection state and image loading were fine: everything worked at scroll offset 0.
## Watch out
A box rejects clicks outside its own size before asking its children, so a Transform inside a SizedBox leaves the click area at the old place. Test sticky content after a scroll. plan/depth-stack has the same pattern around its video gallery.
