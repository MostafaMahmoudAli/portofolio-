import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT F - The Spotlight Showcase.
///
/// A stage on the left, a chapter list on the right. One project is "on air"
/// at a time, shown as a real phone mockup of the app plus its cover art;
/// the list beside it is a film chapter list (01, 02, 03...) where the active
/// row lights up in mint.
///
/// The cinematic idea here is a DIRECTOR'S MONITOR: one shot lit, the rest
/// waiting in the edit bay.
class VariantF extends StatefulWidget {
  const VariantF({super.key});

  @override
  State<VariantF> createState() => _VariantFState();
}

class _VariantFState extends State<VariantF> with SingleTickerProviderStateMixin {
  int _active = 0;

  late final AnimationController _swap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    // Start fully revealed: the stage content must be visible on first paint.
    value: 1,
  );

  late final AnimationController _breathe = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 7),
  );

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_breathe.isAnimating) {
      _breathe.repeat(reverse: true);
    }
  }

  void _select(int index) {
    if (index == _active) return;
    setState(() => _active = index);
    _swap.forward(from: 0);
  }
  @override
  void dispose() {
    _swap.dispose();
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final size = sizeOf(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final project = featured[_active];

    final stage = _Stage(
      project: project,
      swap: _swap,
      breathe: reduce ? null : _breathe,
    );

    final list = _ChapterList(
      active: _active,
      onSelect: _select,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHead(title: 'Featured Projects'),
        const SizedBox(height: 40),
        if (size == ProtoSize.phone)
          Column(
            children: [
              SizedBox(height: 520, child: stage),
              const SizedBox(height: 32),
              list,
            ],
          )
        else
          SizedBox(
            height: 560,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 6, child: stage),
                const SizedBox(width: 40),
                Expanded(flex: 4, child: list),
              ],
            ),
          ),
        const SizedBox(height: 16),
        Text(
          'Variant F · The Spotlight Showcase — pick a chapter to light the stage',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// The lit stage: the real app capture in a device frame, standing on a soft
/// field of light, with the project type set beside it.
class _Stage extends StatelessWidget {
  const _Stage({required this.project, required this.swap, this.breathe});

  final ProtoProject project;
  final Animation<double> swap;
  final Animation<double>? breathe;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final isPhone = MediaQuery.sizeOf(context).width < 600;
    final screens = project.screens;

    // The extra screens become the supporting cast of the stage.
    final supporting = screens.skip(1).take(2).toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0xFF141A19) : const Color(0xFFF1F4EF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: p.surfaceBorder),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // The soft field of light.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: p.isDark
                      ? [const Color(0xFF1A2220), const Color(0xFF111716)]
                      : [const Color(0xFFF7F9F5), const Color(0xFFE9EDE7)],
                ),
              ),
            ),
            const Positioned.fill(child: Vignette(strength: 0.18)),

            // The breathing glow behind the device.
            if (breathe case final breath?)
              Positioned.fill(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: breath,
                    builder: (context, _) => CustomPaint(
                      painter: _BreathPainter(
                        t: breath.value,
                        color: p.accent,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),

            Padding(
              padding: EdgeInsets.all(isPhone ? 24 : 32),
              child: AnimatedBuilder(
                animation: swap,
                builder: (context, child) {
                  final t = Curves.easeOutCubic.transform(swap.value);
                  return Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, (1 - t) * 18),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(width: 26, height: 2, color: p.accent),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            project.status.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: p.accentInk,
                              letterSpacing: 1.2,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // The hero capture.
                        StagedShot(
                          project: project,
                          width: isPhone ? 150 : 200,
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                project.title,
                                style: (isPhone
                                        ? theme.textTheme.headlineSmall
                                        : theme.textTheme.headlineMedium)
                                    ?.copyWith(height: 1.08),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                project.subtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final tech in project.tech.take(5))
                                    TechChip(label: tech),
                                ],
                              ),
                              if (!isPhone && supporting.isNotEmpty) ...[
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    for (final (i, shot) in supporting.indexed) ...[
                                      if (i > 0) const SizedBox(width: 10),
                                      Transform.translate(
                                        offset: Offset(0, i * 12),
                                        child: DeviceShot(
                                          path: shot,
                                          width: 74,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _BreathPainter extends CustomPainter {
  _BreathPainter({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.72, size.height * 0.42);
    final radius = size.shortestSide * (0.34 + t * 0.06);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color.withValues(alpha: 0.26), color.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_BreathPainter old) => old.t != t || old.color != color;
}

/// The chapter list: a numbered index of the work, the active row lit.
class _ChapterList extends StatelessWidget {
  const _ChapterList({required this.active, required this.onSelect});

  final int active;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < featured.length; i++) ...[
          _ChapterRow(
            project: featured[i],
            index: i,
            isActive: i == active,
            onTap: () => onSelect(i),
          ),
          if (i != featured.length - 1)
            Divider(color: p.surfaceBorder, height: 1),
        ],
      ],
    );
  }
}

class _ChapterRow extends StatefulWidget {
  const _ChapterRow({
    required this.project,
    required this.index,
    required this.isActive,
    required this.onTap,
  });

  final ProtoProject project;
  final int index;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_ChapterRow> createState() => _ChapterRowState();
}

class _ChapterRowState extends State<_ChapterRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final lit = widget.isActive;
    final cover = widget.project.cover;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            color: lit
                ? p.accent.withValues(alpha: 0.10)
                : (_hovered
                      ? p.accent.withValues(alpha: 0.05)
                      : Colors.transparent),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 34,
                child: Text(
                  (widget.index + 1).toString().padLeft(2, '0'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: lit ? p.accentInk : p.mutedText,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              // A small still of the project, if it has one.
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: cover == null
                      ? DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.accent.withValues(alpha: 0.16),
                          ),
                          child: Center(
                            child: Text(
                              widget.project.title.substring(0, 1),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: p.accentInk.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        )
                      : Image.network(
                          Uri.base.resolve(cover).toString(),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) =>
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: p.accent.withValues(alpha: 0.16),
                                ),
                              ),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.project.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: lit ? p.text : p.mutedText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.project.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 240),
                opacity: lit ? 1 : 0,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: p.accentInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kept for parity with the math usage in the breathe maths.
double variantFBreathe(double t) => math.sin(t * math.pi);
