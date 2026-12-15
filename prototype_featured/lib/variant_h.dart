import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT H - The Editorial Mosaic.
///
/// An asymmetric, magazine-style composition with no two tiles the same size.
/// One oversized type block anchors the left, the work fills the rest in an
/// irregular rhythm, and everything sits on one continuous light surface.
///
/// The cinematic idea here is a TITLE SEQUENCE: big quiet type, generous
/// negative space, and the work treated as frames cut into the page.
class VariantH extends StatefulWidget {
  const VariantH({super.key, required this.pageScroll});

  final ScrollController pageScroll;

  @override
  State<VariantH> createState() => _VariantHState();
}

class _VariantHState extends State<VariantH> {
  final _keys = List.generate(featured.length, (_) => GlobalKey());
  final _progress = List<double>.filled(featured.length, 0);

  @override
  void initState() {
    super.initState();
    widget.pageScroll.addListener(_onScroll);
    scheduleInitialProgress(_onScroll);
  }

  @override
  void didUpdateWidget(covariant VariantH oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageScroll != widget.pageScroll) {
      oldWidget.pageScroll.removeListener(_onScroll);
      widget.pageScroll.addListener(_onScroll);
    }
  }

  void _onScroll() {
    for (var i = 0; i < _keys.length; i++) {
      final value = viewportProgress(widget.pageScroll, _keys[i]);
      if ((value - _progress[i]).abs() > 0.004) {
        setState(() => _progress[i] = value);
      }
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

    Widget tile(int index, {double? height}) {
      final project = featured[index];
      return _MosaicTile(
        key: _keys[index],
        project: project,
        index: index,
        progress: reduce ? 0.5 : _progress[index],
        height: height,
        big: index == 0,
      );
    }

    Widget layout;
    switch (size) {
      case ProtoSize.phone:
        layout = Column(
          children: [
            for (var i = 0; i < featured.length; i++) ...[
              SizedBox(height: i == 0 ? 300 : 230, child: tile(i)),
              const SizedBox(height: 14),
            ],
          ],
        );
      case ProtoSize.tablet:
        layout = Column(
          children: [
            SizedBox(height: 380, child: tile(0)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: SizedBox(height: 260, child: tile(1))),
                const SizedBox(width: 14),
                Expanded(child: SizedBox(height: 260, child: tile(2))),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: SizedBox(height: 220, child: tile(3))),
                const SizedBox(width: 14),
                Expanded(child: SizedBox(height: 220, child: tile(4))),
                const SizedBox(width: 14),
                Expanded(child: SizedBox(height: 220, child: tile(5))),
              ],
            ),
          ],
        );
      case ProtoSize.desktop:
        layout = Column(
          children: [
            // Row 1: the oversized hero + a tall companion.
            SizedBox(
              height: 400,
              child: Row(
                children: [
                  Expanded(flex: 8, child: tile(0)),
                  const SizedBox(width: 14),
                  Expanded(flex: 4, child: tile(1)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Row 2: three tiles of different widths.
            SizedBox(
              height: 280,
              child: Row(
                children: [
                  Expanded(flex: 5, child: tile(2)),
                  const SizedBox(width: 14),
                  Expanded(flex: 4, child: tile(3)),
                  const SizedBox(width: 14),
                  Expanded(flex: 3, child: tile(4)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            // Row 3: a wide, short band.
            SizedBox(height: 240, child: tile(5)),
          ],
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The oversized type block.
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SELECTED WORK',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: p.accentInk,
                      letterSpacing: 2.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Featured\nProjects',
                    style: (size == ProtoSize.phone
                            ? Theme.of(context).textTheme.headlineLarge
                            : Theme.of(context).textTheme.displayLarge)
                        ?.copyWith(height: 0.98, letterSpacing: -1.5),
                  ),
                ],
              ),
            ),
            if (size != ProtoSize.phone)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 10),
                child: Text(
                  'Six apps shipped\nwith Flutter',
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: p.mutedText,
                    height: 1.5,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 40),
        layout,
        const SizedBox(height: 16),
        Text(
          'Variant H · The Editorial Mosaic — an asymmetric, print-inspired layout',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// One tile of the mosaic: a portrait app capture standing on a soft field,
/// with the title set into the space beside it.
class _MosaicTile extends StatelessWidget {
  const _MosaicTile({
    super.key,
    required this.project,
    required this.index,
    required this.progress,
    required this.big,
    this.height,
  });

  final ProtoProject project;
  final int index;
  final double progress;
  final bool big;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    final settle = Curves.easeOutCubic.transform(
      ((progress - 0.1) / 0.5).clamp(0.0, 1.0),
    );

    return Opacity(
      opacity: (0.35 + settle * 0.65).clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (1 - settle) * 22),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(big ? 22 : 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.isDark ? const Color(0xFF161C1B) : Colors.white,
              borderRadius: BorderRadius.circular(big ? 22 : 16),
              border: Border.all(color: p.surfaceBorder),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // A soft field behind the capture, in the mint family.
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: p.isDark
                          ? [
                              const Color(0xFF1B2221),
                              const Color(0xFF141A19),
                            ]
                          : [
                              const Color(0xFFF1F4EF),
                              const Color(0xFFE7EBE6),
                            ],
                    ),
                  ),
                ),
                // The capture sits left, the type sits right.
                Padding(
                  padding: EdgeInsets.all(big ? 22 : 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        flex: 5,
                        child: Center(
                          child: StagedShot(
                            project: project,
                            width: big ? 132 : 86,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        flex: 6,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (big) ...[
                              Row(
                                children: [
                                  Container(width: 20, height: 2, color: p.accent),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      project.status.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: p.accentInk,
                                            letterSpacing: 1.1,
                                            fontSize: 10,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              project.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: (big
                                      ? theme.textTheme.titleLarge
                                      : theme.textTheme.titleMedium)
                                  ?.copyWith(height: 1.15),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              project.subtitle,
                              maxLines: big ? 3 : 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 11,
                                height: 1.45,
                              ),
                            ),
                            if (big) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 5,
                                runSpacing: 5,
                                children: [
                                  for (final tech in project.tech.take(4))
                                    TechChip(label: tech),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
/// Kept for parity with the math usage in the settle maths.
double variantHSettle(double progress) => math.sin(progress * math.pi);
