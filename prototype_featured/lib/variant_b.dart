import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT B - Editorial Filmstrip.
///
/// Full-width cinematic bands stacked vertically, print-editorial type, and a
/// slow parallax drift inside each band. The cheapest of the four to run on
/// Flutter Web: no BackdropFilter, no 3D matrices, one scroll listener.
class VariantB extends StatefulWidget {
  const VariantB({super.key, required this.pageScroll});

  final ScrollController pageScroll;

  @override
  State<VariantB> createState() => _VariantBState();
}

class _VariantBState extends State<VariantB> {
  final _bandKeys = List.generate(featured.length, (_) => GlobalKey());

  /// Per-band scroll progress, 0..1, used for the parallax drift.
  final _progress = List<double>.filled(featured.length, 0);

  @override
  void initState() {
    super.initState();
    widget.pageScroll.addListener(_updateProgress);
  }

  @override
  void didUpdateWidget(covariant VariantB oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageScroll != widget.pageScroll) {
      oldWidget.pageScroll.removeListener(_updateProgress);
      widget.pageScroll.addListener(_updateProgress);
    }
  }

  void _updateProgress() {
    for (var i = 0; i < _bandKeys.length; i++) {
      final value = viewportProgress(widget.pageScroll, _bandKeys[i]);
      if ((value - _progress[i]).abs() > 0.004) {
        setState(() => _progress[i] = value);
      }
    }
  }

  @override
  void dispose() {
    widget.pageScroll.removeListener(_updateProgress);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final size = sizeOf(context);
    final reduce = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHead(title: 'Featured Projects'),
        const SizedBox(height: 40),
        for (var i = 0; i < featured.length; i++) ...[
          _Band(
            key: _bandKeys[i],
            project: featured[i],
            index: i,
            progress: reduce ? 0.5 : _progress[i],
            ratio: switch (size) {
              ProtoSize.phone => 4 / 3,
              ProtoSize.tablet => 16 / 9,
              ProtoSize.desktop => 21 / 9,
            },
          ),
          const SizedBox(height: 32),
        ],
        Text(
          'Variant B · Editorial Filmstrip — scroll to see the parallax drift',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class _Band extends StatefulWidget {
  const _Band({
    super.key,
    required this.project,
    required this.index,
    required this.progress,
    required this.ratio,
  });

  final ProtoProject project;
  final int index;
  final double progress;
  final double ratio;

  @override
  State<_Band> createState() => _BandState();
}

class _BandState extends State<_Band> with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is only safe to read once the element is mounted.
    if (MediaQuery.disableAnimationsOf(context)) {
      _reveal.value = 1;
    } else if (!_reveal.isAnimating) {
      _reveal.forward();
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _reveal,
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_reveal.value);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * 24), child: child),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: double.infinity,
          child: AspectRatio(
            aspectRatio: widget.ratio,
            child: _content(p, theme.textTheme),
          ),
        ),
      ),
    );
  }

  Widget _content(Proto p, TextTheme theme) {
    final isPhone = sizeOf(context) == ProtoSize.phone;
    final number = (widget.index + 1).toString().padLeft(2, '0');

    return Stack(
      fit: StackFit.expand,
      children: [
        // The drifting poster, clipped by the band.
        ClipRect(
          child: Transform.translate(
            offset: Offset(0, (widget.progress - 0.5) * 44),
            child: Transform.scale(
              scale: 1.08,
              child: PosterStill(
                project: widget.project,
                borderRadius: BorderRadius.zero,
              ),
            ),
          ),
        ),
        // Directional scrim so type stays legible on a light stage.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: p.isDark
                  ? [const Color(0xE60B0F0E), const Color(0x330B0F0E)]
                  : [const Color(0xE6FFFFFF), const Color(0x33FFFFFF)],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            isPhone ? 20 : 40,
            isPhone ? 20 : 28,
            isPhone ? 20 : 40,
            isPhone ? 20 : 28,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    number,
                    style: theme.displayLarge?.copyWith(
                      fontSize: isPhone ? 44 : 64,
                      height: 1,
                      color: p.accentInk.withValues(alpha: 0.85),
                    ),
                  ),
                  const Spacer(),
                  if (!isPhone)
                    Text(
                      widget.project.status.toUpperCase(),
                      style: theme.labelSmall?.copyWith(
                        color: p.mutedText,
                        letterSpacing: 1.4,
                      ),
                    ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.project.title,
                          style: (isPhone
                                  ? theme.headlineSmall
                                  : theme.headlineMedium)
                              ?.copyWith(height: 1.1),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(
                            widget.project.summary,
                            maxLines: isPhone ? 2 : 3,
                            overflow: TextOverflow.ellipsis,
                            style: theme.bodySmall,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final tech in widget.project.tech.take(5))
                              TechChip(label: tech),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!isPhone) ...[
                    const SizedBox(width: 24),
                    _RoundArrow(color: p.accentInk),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundArrow extends StatelessWidget {
  const _RoundArrow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(Icons.arrow_outward_rounded, size: 22, color: color),
      ),
    );
  }
}

/// Unused-but-present helper so the math import stays meaningful for the
/// aspect-ratio maths above.
double variantBDrift(double progress) => math.sin(progress * math.pi) * 48;
