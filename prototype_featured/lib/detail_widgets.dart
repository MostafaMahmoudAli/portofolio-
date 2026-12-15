import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// Shared building blocks for the project DETAIL page prototypes.
///
/// The four detail directions (I, J, K, L) deliberately differ in LAYOUT and
/// MOOD, not in content. Everything they show comes from here, so the only
/// thing the eye compares is the arrangement.

/// The bar at the top of a detail page: back, a quiet label, and the
/// position of this project inside the set.
class DetailTopBar extends StatelessWidget {
  const DetailTopBar({
    super.key,
    required this.index,
    required this.total,
    this.onBack,
  });

  final int index;
  final int total;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.surfaceBorder),
            ),
            child: Icon(
              Icons.arrow_back_rounded,
              size: 18,
              color: p.text,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            'Featured Projects',
            style: theme.textTheme.labelSmall?.copyWith(color: p.mutedText),
          ),
        ),
        Text(
          '${(index + 1).toString().padLeft(2, '0')} / '
          '${total.toString().padLeft(2, '0')}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: p.accentInk,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

/// A definition strip: label above value, hairline rules between columns.
/// Used instead of a row of chips so the facts read as metadata.
class FactsRow extends StatelessWidget {
  const FactsRow({super.key, required this.facts});

  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: p.surfaceBorder),
          bottom: BorderSide(color: p.surfaceBorder),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < facts.length; i++) ...[
              if (i > 0)
                Container(
                  width: 1,
                  height: 34,
                  color: p.surfaceBorder,
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: i == 0 ? 0 : 18,
                    end: i == facts.length - 1 ? 0 : 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        facts[i].$1.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: p.mutedText,
                          fontSize: 11,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        facts[i].$2,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Big numerals. [dark] is for the cinematic band, where the surface behind
/// them is dark instead of the page background.
class StatGrid extends StatelessWidget {
  const StatGrid({
    super.key,
    required this.stats,
    this.dark = false,
  });

  final List<(String, String)> stats;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final valueColor = dark ? Colors.white : p.text;
    final labelColor = dark ? Colors.white70 : p.mutedText;

    return Wrap(
      spacing: 28,
      runSpacing: 24,
      children: [
        for (final stat in stats)
          SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stat.$1,
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 40,
                    height: 1,
                    color: valueColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  stat.$2.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: labelColor,
                    fontSize: 11,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The achievement bullets as a numbered narrative: a large mint numeral
/// beside each line, instead of a checkmark in a row.
class NarrativeList extends StatelessWidget {
  const NarrativeList({
    super.key,
    required this.bullets,
    this.numbered = true,
    this.size = 17,
  });

  final List<String> bullets;
  final bool numbered;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < bullets.length; i++) ...[
          if (i > 0) const SizedBox(height: 26),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 48,
                child: numbered
                    ? Text(
                        (i + 1).toString().padLeft(2, '0'),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: p.accentInk,
                          fontSize: 20,
                          height: 1.35,
                        ),
                      )
                    : Icon(
                        Icons.check_rounded,
                        size: 20,
                        color: p.accentInk,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  bullets[i],
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: size,
                    height: 1.55,
                    color: p.text,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A video player panel: a poster still inside a player chrome, with a play
/// affordance and a scrubber. The prototype has no decoder, so the poster
/// stands in for the first frame — the chrome is what carries the idea.
class PlayerPanel extends StatelessWidget {
  const PlayerPanel({
    super.key,
    required this.project,
    this.caption,
    this.height = 300,
    this.showChrome = true,
  });

  final ProtoProject project;
  final String? caption;
  final double height;
  final bool showChrome;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final cover = project.cover;

    final poster = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // A phone screen recording inside a landscape player: the whole
            // portrait frame is kept, letterboxed on a dark field.
            ColoredBox(
              color: const Color(0xFF141918),
              child: cover == null
                  ? const TypeTileFallback()
                  : Image.network(
                      Uri.base.resolve(cover).toString(),
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stack) =>
                          const TypeTileFallback(),
                    ),
            ),
            // A scrim so the play button always reads.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
            Center(
              child: Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  size: 32,
                  color: const Color(0xFF15191A),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showChrome)
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.isDark ? const Color(0xFF1E2423) : const Color(0xFF23272A),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: poster,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        size: 20,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 0.32,
                            child: Container(
                              decoration: BoxDecoration(
                                color: p.accent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '0:48',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          poster,
        if (caption != null) ...[
          const SizedBox(height: 10),
          Text(
            caption!,
            style: theme.textTheme.labelSmall?.copyWith(color: p.mutedText),
          ),
        ],
      ],
    );
  }
}

/// The stand-in for a project with no media inside a player frame.
class TypeTileFallback extends StatelessWidget {
  const TypeTileFallback({super.key});

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            p.accent.withValues(alpha: p.isDark ? 0.18 : 0.30),
            p.accent.withValues(alpha: 0.06),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.photo_camera_back_outlined,
          size: 34,
          color: p.accentInk.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}

/// A horizontal reel of the real in-app screenshots.
class ScreensReel extends StatelessWidget {
  const ScreensReel({
    super.key,
    required this.screens,
    this.width = 132,
    this.gap = 16,
  });

  final List<String> screens;
  final double width;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (screens.isEmpty) {
      final p = Proto.of(context);
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: p.accent.withValues(alpha: 0.08),
          border: Border.all(color: p.surfaceBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            'Screenshots pending — media is not on disk yet.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < screens.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            DeviceShot(path: screens[i], width: width),
          ],
        ],
      ),
    );
  }
}

/// Three sibling projects, so the page ends by offering somewhere to go.
class RelatedWork extends StatelessWidget {
  const RelatedWork({
    super.key,
    required this.projects,
    required this.current,
  });

  final List<ProtoProject> projects;
  final ProtoProject current;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final others = projects
        .where((project) => project.slug != current.slug)
        .take(3)
        .toList();

    // IntrinsicHeight gives the cards a shared height, so the row can still
    // stretch them without asking for an infinite height.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        for (var i = 0; i < others.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.surfaceBorder),
                color: p.isDark
                    ? const Color(0xFF141817)
                    : Colors.white.withValues(alpha: 0.55),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 150,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: others[i].cover == null
                            ? const TypeTileFallback()
                            : Image.network(
                                Uri.base.resolve(others[i].cover!).toString(),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stack) =>
                                    const TypeTileFallback(),
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      others[i].title,
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      others[i].subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        ],
      ),
    );
  }
}

/// The previous / next pair at the foot of the page.
class PrevNextRow extends StatelessWidget {
  const PrevNextRow({super.key, required this.previous, required this.next});

  final ProtoProject previous;
  final ProtoProject next;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    Widget button(ProtoProject project, bool isNext) {
      return Expanded(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.surfaceBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (!isNext) ...[
                  Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                    color: p.mutedText,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isNext ? 'NEXT PROJECT' : 'PREVIOUS PROJECT',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: p.mutedText,
                          fontSize: 10,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        project.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isNext) ...[
                  const SizedBox(width: 12),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: p.mutedText,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        button(previous, false),
        const SizedBox(width: 16),
        button(next, true),
      ],
    );
  }
}

/// The small eyebrow + rule used to open a section.
class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.text, this.dark = false});

  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return Row(
      children: [
        SizedBox(
          width: 28,
          child: Divider(
            color: dark ? p.accent : p.accentInk,
            thickness: 1,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          text.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: dark ? p.accent : p.accentInk,
            letterSpacing: 1.4,
          ),
        ),
      ],
    );
  }
}
