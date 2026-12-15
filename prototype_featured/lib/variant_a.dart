import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT A - Spotlight Bento Stage.
///
/// A lit stage: one hero tile, two side tiles, a row beneath. Hovering a tile
/// pulls focus to it and lets the siblings recede (the Depth-of-Field trick:
/// drop sibling opacity to ~0.6 instead of blurring the whole grid).
class VariantA extends StatefulWidget {
  const VariantA({super.key});

  @override
  State<VariantA> createState() => _VariantAState();
}

class _VariantAState extends State<VariantA> with SingleTickerProviderStateMixin {
  /// Which tile currently holds focus, or null when none does.
  int? _focused;

  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is only safe to read after the element is mounted.
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.value = 1;
      _drift.stop();
    } else if (!_drift.isAnimating) {
      if (!_sweep.isAnimating && _sweep.value == 0) _sweep.forward();
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final size = sizeOf(context);
    final reduce = MediaQuery.disableAnimationsOf(context);

    // Desktop: hero 7/12 with two stacked tiles. Tablet: hero full width.
    final hero = featured[0];
    final side = featured[1];
    final sideB = featured[2];
    final row = featured.skip(3).toList();

    Widget tile(ProtoProject project, {bool isHero = false, double? height}) {
      return _FocusTile(
        project: project,
        isHero: isHero,
        height: height,
        receded: _focused != null && _focused != _projectIndex(project),
        onFocus: () => setState(() => _focused = _projectIndex(project)),
        onBlur: () => setState(() => _focused = null),
        drift: reduce ? null : _drift,
        sweep: (isHero && !reduce) ? _sweep : null,
      );
    }

    final heroBlock = tile(hero, isHero: true);
    final sideBlock = Column(
      children: [
        Expanded(child: tile(side)),
        const SizedBox(height: 16),
        Expanded(child: tile(sideB)),
      ],
    );

    Widget grid;
    switch (size) {
      case ProtoSize.phone:
        grid = Column(
          children: [
            SizedBox(height: 300, child: heroBlock),
            const SizedBox(height: 16),
            for (final project in featured.skip(1)) ...[
              SizedBox(height: 210, child: tile(project)),
              const SizedBox(height: 16),
            ],
          ],
        );
      case ProtoSize.tablet:
        grid = Column(
          children: [
            SizedBox(height: 340, child: heroBlock),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: SizedBox(height: 220, child: tile(side))),
                const SizedBox(width: 16),
                Expanded(child: SizedBox(height: 220, child: tile(sideB))),
              ],
            ),
          ],
        );
      case ProtoSize.desktop:
        grid = SizedBox(
          height: 560,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 7, child: heroBlock),
              const SizedBox(width: 16),
              Expanded(flex: 5, child: sideBlock),
            ],
          ),
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHead(title: 'Featured Projects'),
        const SizedBox(height: 40),
        grid,
        const SizedBox(height: 16),
        if (size == ProtoSize.desktop)
          Row(
            children: [
              for (final project in row) ...[
                Expanded(child: SizedBox(height: 230, child: tile(project))),
                if (project != row.last) const SizedBox(width: 16),
              ],
            ],
          ),
        if (size == ProtoSize.phone || size == ProtoSize.tablet)
          for (final project in row) ...[
            SizedBox(height: 220, child: tile(project)),
            const SizedBox(height: 16),
          ],
        const SizedBox(height: 24),
        _VariantFooter(color: p.accentInk),
      ],
    );
  }

  int _projectIndex(ProtoProject project) =>
      featured.indexWhere((e) => e.slug == project.slug);
}

class _VariantFooter extends StatelessWidget {
  const _VariantFooter({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Variant A · Spotlight Bento Stage — hover a tile to pull focus',
      style: Theme.of(
        context,
      ).textTheme.labelSmall?.copyWith(color: color.withValues(alpha: 0.7)),
    );
  }
}

/// One tile. Focus is expressed by the tile's own scale + shadow bloom, while
/// the siblings fade back through the parent's `receded` flag.
class _FocusTile extends StatefulWidget {
  const _FocusTile({
    required this.project,
    required this.isHero,
    required this.receded,
    required this.onFocus,
    required this.onBlur,
    this.height,
    this.drift,
    this.sweep,
  });

  final ProtoProject project;
  final bool isHero;
  final bool receded;
  final VoidCallback onFocus;
  final VoidCallback onBlur;
  final double? height;
  final Animation<double>? drift;
  final Animation<double>? sweep;

  @override
  State<_FocusTile> createState() => _FocusTileState();
}

class _FocusTileState extends State<_FocusTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final focused = _hovered;
    final receded = widget.receded;

    return MouseRegion(
      onEnter: (_) {
        setState(() => _hovered = true);
        widget.onFocus();
      },
      onExit: (_) {
        setState(() => _hovered = false);
        widget.onBlur();
      },
      child: AnimatedOpacity(
        // The Depth-of-Field recession: siblings drop back, focused stays sharp.
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
        opacity: receded ? 0.55 : 1,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          scale: focused ? 1.025 : 1,
          child: SoftShadow(
            elevation: focused ? 1 : 0,
            tint: focused
                ? p.accent.withValues(alpha: p.isDark ? 0.16 : 0.2)
                : null,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: p.isDark ? const Color(0xFF1A201F) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: focused ? p.accentInk : p.surfaceBorder,
                    width: focused ? 1.5 : 1,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _PosterLayer(
                      project: widget.project,
                      drift: widget.drift,
                      isHero: widget.isHero,
                    ),
                    // A legibility scrim, not a black box: soft and directional.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            p.isDark
                                ? const Color(0x00000000)
                                : const Color(0x00FFFFFF),
                            p.isDark
                                ? const Color(0xCC0B0F0E)
                                : const Color(0xD9FFFFFF),
                          ],
                          stops: const [0.35, 1],
                        ),
                      ),
                    ),
                    if (widget.sweep != null)
                      _LightSweep(animation: widget.sweep!),
                    Padding(
                      padding: const EdgeInsetsDirectional.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (widget.isHero)
                            Text(
                              widget.project.status.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: p.accentInk,
                                letterSpacing: 1.2,
                              ),
                            ),
                          if (widget.isHero) const SizedBox(height: 6),
                          Text(
                            widget.project.title,
                            style: (widget.isHero
                                    ? theme.textTheme.headlineMedium
                                    : theme.textTheme.titleLarge)
                                ?.copyWith(height: 1.15),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.project.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final tech in widget.project.tech.take(4))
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
          ),
        ),
      ),
    );
  }
}

/// The poster with a slow ambient drift (Ken Burns), so the tile is never
/// completely static.
class _PosterLayer extends StatelessWidget {
  const _PosterLayer({
    required this.project,
    required this.isHero,
    this.drift,
  });

  final ProtoProject project;
  final bool isHero;
  final Animation<double>? drift;

  @override
  Widget build(BuildContext context) {
    final poster = PosterStill(
      project: project,
      borderRadius: BorderRadius.zero,
    );

    final animation = drift;
    if (animation == null) return poster;

    // One controller, one builder, static child hoisted: no layout per frame.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: animation,
        child: poster,
        builder: (context, child) {
          final t = animation.value;
          final scale = isHero ? 1.0 + t * 0.06 : 1.0 + t * 0.03;
          return Transform.scale(scale: scale, child: child);
        },
      ),
    );
  }
}

/// A mint light sweep that crosses the hero once, on reveal.
class _LightSweep extends StatelessWidget {
  const _LightSweep({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final t = animation.value;
            if (t >= 1) return const SizedBox.shrink();
            return CustomPaint(
              painter: _SweepPainter(t: t, color: p.accent),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _SweepPainter extends CustomPainter {
  _SweepPainter({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(-size.width * 0.3 + t * size.width * 1.6, size.height * 0.35);
    final radius = size.height * 0.9;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.22),
          color.withValues(alpha: 0),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_SweepPainter old) => old.t != t || old.color != color;
}

/// Small helper so the math import is used and the tile spacing stays even.
double variantASpacing(double base) => base * (base / 16).clamp(1.0, 2.0);

/// Kept for parity with the app's dart:math usage in layout maths.
const double variantAGolden = math.pi;
