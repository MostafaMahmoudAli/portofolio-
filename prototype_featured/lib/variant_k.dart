import 'package:flutter/material.dart';

import 'data.dart';
import 'detail_widgets.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT K — The Cinematic Showcase.
///
/// The detail page opens on a dark band — the only dark surface in the whole
/// site — with the walkthrough as the hero. Then the page returns to the
/// light theme for the story, the numbers and the screens.
///
/// Layout: a full-bleed dark hero, then a light body: stats, narrative,
/// a horizontal screens reel, related work.
///
/// Mood: dark, letterboxed, projector-like. Cinema inside a light document,
/// so it punctuates the page instead of fighting it.
class VariantK extends StatefulWidget {
  const VariantK({super.key, required this.pageScroll});

  final ScrollController pageScroll;

  @override
  State<VariantK> createState() => _VariantKState();
}

class _VariantKState extends State<VariantK>
    with SingleTickerProviderStateMixin {
  static final _project = featured[0];

  /// A single light-leak sweep across the hero band.
  late final AnimationController _leak = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  );

  final _statsKey = GlobalKey();
  double _statsProgress = 0;

  @override
  void initState() {
    super.initState();
    widget.pageScroll.addListener(_onScroll);
    scheduleInitialProgress(_onScroll);
  }

  @override
  void didUpdateWidget(covariant VariantK oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageScroll != widget.pageScroll) {
      oldWidget.pageScroll.removeListener(_onScroll);
      widget.pageScroll.addListener(_onScroll);
    }
  }

  void _onScroll() {
    final value = viewportProgress(widget.pageScroll, _statsKey);
    if ((value - _statsProgress).abs() > 0.004) {
      setState(() => _statsProgress = value);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_leak.isAnimating) {
      _leak.repeat();
    }
  }

  @override
  void dispose() {
    _leak.dispose();
    widget.pageScroll.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final size = sizeOf(context);
    final isPhone = size == ProtoSize.phone;
    final project = _project;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DetailTopBar(index: 0, total: featured.length),
        const SizedBox(height: 24),

        // ── The dark hero band ───────────────────────────────────────────
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: double.infinity,
            color: const Color(0xFF0E1110),
            child: Stack(
              children: [
                // The light leak: one soft warm sweep, painted not blurred.
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _leak,
                      builder: (context, _) {
                        final t = _leak.value;
                        final dx = -0.4 + t * 1.8;
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(dx - 0.6, -0.8),
                              end: Alignment(dx + 0.6, 0.9),
                              colors: [
                                p.accent.withValues(alpha: 0.16),
                                p.accent.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 28, 28, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.play_circle_outline_rounded,
                            size: 16,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'WALKTHROUGH · ${project.videoCaption.toUpperCase()}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.6),
                              letterSpacing: 1.6,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      // The title over the lower third.
                      Text(
                        project.title,
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: isPhone ? 38 : 58,
                          height: 1.05,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Text(
                          project.subtitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 17,
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                      // The player, inset into the dark band.
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: _HeroPlayer(project: project),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 44),

        // ── The numbers ──────────────────────────────────────────────────
        Container(
          key: _statsKey,
          padding: const EdgeInsets.symmetric(vertical: 26),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: p.surfaceBorder),
              bottom: BorderSide(color: p.surfaceBorder),
            ),
          ),
          child: Opacity(
            opacity: captureMode
                ? 1.0
                : (0.25 + _statsProgress * 0.75).clamp(0.0, 1.0),
            child: StatGrid(stats: project.stats),
          ),
        ),
        const SizedBox(height: 44),

        // ── The story ────────────────────────────────────────────────────
        const SectionLabel(text: 'The work'),
        const SizedBox(height: 20),
        NarrativeList(bullets: project.bullets),
        const SizedBox(height: 40),

        FactsRow(facts: project.facts),
        const SizedBox(height: 44),

        // ── The screens, as a reel ───────────────────────────────────────
        const SectionLabel(text: 'Screens'),
        const SizedBox(height: 20),
        ScreensReel(screens: project.screens, width: 150),
        const SizedBox(height: 44),

        RelatedWork(projects: featured, current: project),
        const SizedBox(height: 24),
        PrevNextRow(
          previous: featured[featured.length - 1],
          next: featured[1],
        ),
        const SizedBox(height: 36),
        Text(
          'Variant K · The Cinematic Showcase — a dark hero, then a light '
          'document',
          style: theme.textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// The player inside the dark band: a poster, a play button and a scrubber,
/// with the poster bleeding into the band behind it.
class _HeroPlayer extends StatelessWidget {
  const _HeroPlayer({required this.project});

  final ProtoProject project;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final cover = project.cover;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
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
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.10),
                        Colors.black.withValues(alpha: 0.45),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.94),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      size: 36,
                      color: Color(0xFF15191A),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Row(
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: 0.34,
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
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
