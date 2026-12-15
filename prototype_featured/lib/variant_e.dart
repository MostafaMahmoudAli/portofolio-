import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT E - The Depth Gallery.
///
/// A gallery wall, not a grid. Each project is a wide "plate" that hangs in
/// the section like a framed print: a soft blurred copy of the image sits
/// behind it, the real image floats on top with a deep diffuse shadow, and the
/// text sits in the margin beside it rather than on top of it.
///
/// The cinematic idea here is a MUSEUM PLATE: the work is the object, the
/// type is the wall label.
class VariantE extends StatefulWidget {
  const VariantE({super.key, required this.pageScroll});

  final ScrollController pageScroll;

  @override
  State<VariantE> createState() => _VariantEState();
}

class _VariantEState extends State<VariantE> {
  final _keys = List.generate(featured.length, (_) => GlobalKey());
  final _progress = List<double>.filled(featured.length, 0);

  @override
  void initState() {
    super.initState();
    widget.pageScroll.addListener(_onScroll);
    scheduleInitialProgress(_onScroll);
  }

  @override
  void didUpdateWidget(covariant VariantE oldWidget) {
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHead(title: 'Featured Projects'),
        const SizedBox(height: 8),
        Text(
          'Selected work, presented like plates in a gallery.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: p.mutedText,
          ),
        ),
        const SizedBox(height: 48),
        for (var i = 0; i < featured.length; i++) ...[
          _Plate(
            key: _keys[i],
            project: featured[i],
            index: i,
            progress: reduce ? 0.5 : _progress[i],
            size: size,
            // Alternate the label to the other side, gallery-wall rhythm.
            flip: i.isOdd,
          ),
          SizedBox(height: size == ProtoSize.phone ? 48 : 72),
        ],
        Text(
          'Variant E · The Depth Gallery — scroll to bring each plate into focus',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({
    super.key,
    required this.project,
    required this.index,
    required this.progress,
    required this.size,
    required this.flip,
  });

  final ProtoProject project;
  final int index;
  final double progress;
  final ProtoSize size;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    final isPhone = size == ProtoSize.phone;

    // The plate settles as it crosses the middle of the viewport.
    final settle = Curves.easeOutCubic.transform(
      ((progress - 0.15) / 0.45).clamp(0.0, 1.0),
    );
    // A slow parallax: the plate drifts up while the label drifts less.
    final plateShift = (0.5 - progress) * 40;
    final labelShift = (0.5 - progress) * 16;

    final label = _WallLabel(project: project, index: index, settle: settle);

    Widget row;
    if (isPhone) {
      row = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Transform.translate(
            offset: Offset(0, plateShift),
            child: Center(child: StagedShot(project: project, width: 210)),
          ),
          const SizedBox(height: 24),
          Transform.translate(offset: Offset(0, labelShift), child: label),
        ],
      );
    } else {
      // The plate keeps a fixed height so the Row has a bounded cross axis.
      final plateBox = Expanded(
        flex: 7,
        child: Transform.translate(
          offset: Offset(0, plateShift),
          child: Center(child: StagedShot(project: project, width: 230)),
        ),
      );
      final labelBox = Expanded(flex: 4, child: label);
      row = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: flip
            ? [
                SizedBox(width: 48),
                labelBox,
                const SizedBox(width: 40),
                plateBox,
              ]
            : [
                plateBox,
                const SizedBox(width: 40),
                labelBox,
                SizedBox(width: 48),
              ],
      );
    }

    return Opacity(
      opacity: (0.25 + settle * 0.75).clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (1 - settle) * 28),
        child: row,
      ),
    );
  }
}

/// The wall label: the title, summary and stack, set like a museum caption.
class _WallLabel extends StatelessWidget {
  const _WallLabel({
    required this.project,
    required this.index,
    required this.settle,
  });

  final ProtoProject project;
  final int index;
  final double settle;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 2,
              color: p.accentInk,
            ),
            const SizedBox(width: 12),
            Text(
              (index + 1).toString().padLeft(2, '0'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: p.accentInk,
                letterSpacing: 1.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          project.title,
          style: theme.textTheme.headlineMedium?.copyWith(height: 1.1),
        ),
        const SizedBox(height: 10),
        Text(
          project.subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(color: p.mutedText),
        ),
        const SizedBox(height: 16),
        Text(
          project.summary,
          style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final tech in project.tech.take(4)) TechChip(label: tech),
          ],
        ),
        const SizedBox(height: 18),
        if (project.status.isNotEmpty)
          Text(
            project.status.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: p.accentInk.withValues(alpha: 0.85),
              letterSpacing: 1.2,
              fontSize: 11,
            ),
          ),
      ],
    );
  }
}

/// Kept for parity with the math usage in the settle maths.
double variantESettle(double progress) => math.sin(progress * math.pi);
