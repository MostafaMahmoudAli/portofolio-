import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT C - Depth Stack Carousel.
///
/// One project presented large in the centre; the others recede behind it in a
/// 3D coverflow. The rotation is a Transform matrix, so it stays on the
/// compositor and never triggers layout.
class VariantC extends StatefulWidget {
  const VariantC({super.key});

  @override
  State<VariantC> createState() => _VariantCState();
}

class _VariantCState extends State<VariantC> with SingleTickerProviderStateMixin {
  int _index = 0;

  late final AnimationController _transition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  void _goTo(int next) {
    if (next == _index || _transition.isAnimating) return;
    setState(() => _index = next);
    _transition.forward(from: 0);
  }

  @override
  void dispose() {
    _transition.dispose();
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final size = sizeOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHead(title: 'Featured Projects'),
        const SizedBox(height: 40),
        SizedBox(
          height: switch (size) {
            ProtoSize.phone => 520,
            ProtoSize.tablet => 620,
            ProtoSize.desktop => 660,
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              // The atmospheric haze behind the stack.
              const Positioned.fill(child: _Haze()),
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _transition,
                  builder: (context, _) => _buildStack(p, size),
                ),
              ),
              PositionedDirectional(
                bottom: 0,
                start: 0,
                end: 0,
                child: _Controls(
                  index: _index,
                  total: featured.length,
                  onPrev: () => _goTo((_index - 1 + featured.length) % featured.length),
                  onNext: () => _goTo((_index + 1) % featured.length),
                  onPick: _goTo,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Variant C · Depth Stack Carousel — use the arrows to move through the stack',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildStack(Proto p, ProtoSize size) {
    // Relative position of each card: 0 = focused, negative = behind.
    final positions = <double>[];
    for (var i = 0; i < featured.length; i++) {
      var rel = (i - _index).toDouble();
      if (rel > featured.length / 2) rel -= featured.length;
      if (rel < -featured.length / 2) rel += featured.length;
      positions.add(rel);
    }

    // Draw back-to-front so the focused card is painted last.
    final order = positions.asMap().entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    return Stack(
      alignment: Alignment.center,
      children: [
        for (final entry in order)
          _Card(
            project: featured[entry.key],
            rel: entry.value,
            isFocused: entry.key == _index,
            onTap: () => _goTo(entry.key),
            float: MediaQuery.disableAnimationsOf(context) ? null : _float,
            p: p,
            size: size,
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.project,
    required this.rel,
    required this.isFocused,
    required this.onTap,
    required this.p,
    required this.size,
    this.float,
  });

  final ProtoProject project;
  final double rel;
  final bool isFocused;
  final VoidCallback onTap;
  final Proto p;
  final ProtoSize size;
  final Animation<double>? float;

  /// Horizontal distance between two neighbouring cards in the fan.
  double get spreadStep => switch (size) {
    ProtoSize.phone => 130,
    ProtoSize.tablet => 190,
    ProtoSize.desktop => 230,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final depth = rel.abs();
    final visible = depth <= 3;

    if (!visible) return const SizedBox.shrink();

    // Behind cards: pushed back on Z, rotated away, faded down.
    final rotateY = -rel * 13.0;
    final scale = 1 - depth * 0.08;
    final opacity = (1 - depth * 0.22).clamp(0.0, 1.0);

    final card = GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: SoftShadow(
          elevation: isFocused ? 1 : 0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.isDark ? const Color(0xFF1A201F) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isFocused ? p.accentInk : p.surfaceBorder,
                  width: isFocused ? 1.5 : 1,
                ),
              ),
              child: SizedBox(
                width: switch (size) {
                  ProtoSize.phone => 300.0,
                  ProtoSize.tablet => 420.0,
                  ProtoSize.desktop => 520.0,
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PosterStill(
                      project: project,
                      borderRadius: BorderRadius.zero,
                    ),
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
                                ? const Color(0xD90B0F0E)
                                : const Color(0xE6FFFFFF),
                          ],
                          stops: const [0.3, 1],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            project.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            project.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final tech in project.tech.take(4))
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

    final transformed = Transform(
      transform: Matrix4.identity()
        ..setEntry(3, 2, 0.0012)
        ..rotateY(rotateY * math.pi / 180)
        ..scaleByDouble(scale, scale, 1, 1),
      alignment: Alignment.center,
      child: Opacity(opacity: opacity, child: card),
    );

    // Spread the stack sideways so the receding cards fan out.
    final spread = Transform.translate(
      offset: Offset(rel * spreadStep, 0),
      child: transformed,
    );

    // The focused card breathes very slightly, so the stage never feels dead.
    final animation = float;
    if (animation == null || !isFocused) return spread;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: animation,
        child: spread,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, (animation.value - 0.5) * 8),
          child: child,
        ),
      ),
    );
  }
}

/// A drifting mint haze behind the stack. Painted, not blurred, so it costs
/// one gradient rather than a BackdropFilter.
class _Haze extends StatefulWidget {
  const _Haze();

  @override
  State<_Haze> createState() => _HazeState();
}

class _HazeState extends State<_Haze> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _HazePainter(t: _controller.value, color: p.accent),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _HazePainter extends CustomPainter {
  _HazePainter({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;
    final c1 = Offset(
      size.width * (0.30 + 0.06 * math.sin(angle)),
      size.height * (0.35 + 0.05 * math.cos(angle)),
    );
    final c2 = Offset(
      size.width * (0.72 + 0.05 * math.cos(angle * 0.7)),
      size.height * (0.62 + 0.05 * math.sin(angle * 0.9)),
    );
    void blob(Offset center, double radius, double alpha) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    blob(c1, size.shortestSide * 0.55, 0.16);
    blob(c2, size.shortestSide * 0.42, 0.10);
  }

  @override
  bool shouldRepaint(_HazePainter old) => old.t != t || old.color != color;
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.index,
    required this.total,
    required this.onPrev,
    required this.onNext,
    required this.onPick,
  });

  final int index;
  final int total;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Arrow(icon: Icons.chevron_left_rounded, onTap: onPrev, color: p.text),
        const SizedBox(width: 20),
        for (var i = 0; i < total; i++) ...[
          GestureDetector(
            onTap: () => onPick(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              width: i == index ? 26 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i == index ? p.accentInk : p.surfaceBorder,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
        const SizedBox(width: 20),
        _Arrow(icon: Icons.chevron_right_rounded, onTap: onNext, color: p.text),
        const SizedBox(width: 20),
        Text(
          '${(index + 1).toString().padLeft(2, '0')} / ${total.toString().padLeft(2, '0')}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: p.mutedText,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.onTap, required this.color});

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: icon == Icons.chevron_left_rounded ? 'Previous project' : 'Next project',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.28)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(icon, size: 22, color: color),
            ),
          ),
        ),
      ),
    );
  }
}
