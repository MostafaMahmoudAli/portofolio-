import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT D - Scrollytelling Chapters.
///
/// Each project is a chapter. Scroll position scrubs a three-layer parallax
/// (backdrop 0.35x, mid 0.65x, foreground 1x) and cross-fades between
/// chapters. This is the heaviest of the four: it needs a scroll listener, a
/// tall scroll runway, and an RTL-aware direction.
class VariantD extends StatefulWidget {
  const VariantD({super.key, required this.pageScroll});

  /// The page's scroll controller: the chapter runway is driven by the same
  /// scroll the user already uses, not by a separate nested scroller.
  final ScrollController pageScroll;

  @override
  State<VariantD> createState() => _VariantDState();
}

class _VariantDState extends State<VariantD> {
  final _runwayKey = GlobalKey();

  /// Progress through the whole runway, 0..1.
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    widget.pageScroll.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(covariant VariantD oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageScroll != widget.pageScroll) {
      oldWidget.pageScroll.removeListener(_onScroll);
      widget.pageScroll.addListener(_onScroll);
    }
  }

  void _onScroll() {
    if (!widget.pageScroll.hasClients) return;
    final box = _runwayKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    // The runway is pinned for the length of its own height.
    final total = box.size.height;
    if (total <= 0) return;
    final value = ((-top) / total).clamp(0.0, 1.0);
    if ((value - _progress).abs() > 0.003) {
      setState(() => _progress = value);
    }
  }

  @override
  void dispose() {
    widget.pageScroll.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final size = sizeOf(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final count = featured.length;

    // Each chapter gets an equal slice of the runway.
    final chapterProgress = _progress * count;
    final active = chapterProgress.floor().clamp(0, count - 1);
    final local = (chapterProgress - active).clamp(0.0, 1.0);

    // Height of the runway: one viewport of scroll per chapter.
    final runwayHeight = count * (size == ProtoSize.phone ? 320.0 : 420.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHead(title: 'Featured Projects'),
        const SizedBox(height: 32),
        SizedBox(
          key: _runwayKey,
          height: runwayHeight,
          child: Stack(
            children: [
              // Layer 1: the backdrop washes.
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: widget.pageScroll,
                  builder: (context, _) => _BackdropLayer(
                    active: active,
                    local: reduce ? 0.5 : local,
                    progress: reduce ? 0.5 : _progress,
                  ),
                ),
              ),
              // Layer 2: the chapter content.
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: widget.pageScroll,
                  builder: (context, _) => _Chapter(
                    project: featured[active],
                    index: active,
                    local: reduce ? 0.5 : local,
                    size: size,
                  ),
                ),
              ),
              // Layer 3: the chapter progress rail.
              PositionedDirectional(
                top: 0,
                bottom: 0,
                end: 24,
                child: _Rail(
                  active: active,
                  count: count,
                  local: reduce ? 0.5 : local,
                  color: p.accentInk,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Variant D · Scrollytelling Chapters — scroll through the runway to move between chapters',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// The three parallax washes behind the chapter.
class _BackdropLayer extends StatelessWidget {
  const _BackdropLayer({
    required this.active,
    required this.local,
    required this.progress,
  });

  final int active;
  final double local;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: p.isDark
                  ? [const Color(0xFF171C1B), const Color(0xFF1F2625)]
                  : [const Color(0xFFF6F7F3), const Color(0xFFEFF1EC)],
            ),
          ),
        ),
        // Mid layer: a soft mint wash that drifts with the scroll.
        Transform.translate(
          offset: Offset(0, -progress * 120),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.6 + local * 0.4, 0.6 - local * 0.5),
                radius: 0.9,
                colors: [
                  p.accent.withValues(alpha: p.isDark ? 0.20 : 0.22),
                  p.accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        const Positioned.fill(child: GrainOverlay(opacity: 0.03)),
      ],
    );
  }
}

/// The foreground chapter card, cross-fading and sliding with the scrub.
class _Chapter extends StatelessWidget {
  const _Chapter({
    required this.project,
    required this.index,
    required this.local,
    required this.size,
  });

  final ProtoProject project;
  final int index;
  final double local;
  final ProtoSize size;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final isPhone = size == ProtoSize.phone;

    // Fade the chapter out at the end of its slice, in at the start.
    final opacity = (1 - (local - 0.55).abs() * 1.6).clamp(0.0, 1.0);
    // Foreground moves at 1x: it slides up as the chapter advances.
    final lift = -local * 60;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        isPhone ? 20 : 48,
        24,
        isPhone ? 20 : 56,
        24,
      ),
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(0, lift),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Text(
                    (index + 1).toString().padLeft(2, '0'),
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontSize: isPhone ? 40 : 56,
                      height: 1,
                      color: p.accentInk.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      project.status.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: p.mutedText,
                        letterSpacing: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isPhone ? 320 : 620),
                child: PosterStill(
                  project: project,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isPhone ? 320 : 620),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title,
                      style: (isPhone
                              ? theme.textTheme.headlineSmall
                              : theme.textTheme.headlineMedium)
                          ?.copyWith(height: 1.1),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      project.summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: p.mutedText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tech in project.tech.take(5))
                          TechChip(label: tech),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The vertical progress rail on the leading edge.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.active,
    required this.count,
    required this.local,
    required this.color,
  });

  final int active;
  final int count;
  final double local;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final overall = ((active + local) / count).clamp(0.0, 1.0);

    return SizedBox(
      width: 2,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.surfaceBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          FractionallySizedBox(
            heightFactor: overall,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kept for parity with the math usage in the parallax maths.
double variantDDepth(double local) => math.sin(local * math.pi) * 60;
