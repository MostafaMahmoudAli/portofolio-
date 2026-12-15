import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT G - The Film Strip.
///
/// A single horizontal strip of frames that travels left as you scroll down
/// the page. Each project occupies one "reel" of frames: the cover art, then
/// its real in-app screenshots, then the title card.
///
/// The cinematic idea here is a STRIP OF FILM: a continuous horizontal band
/// with sprocket holes down the top and bottom, read by scrolling vertically.
/// It is the most distinctive of the four, and the one that reads as "motion"
/// in a way the others do not.
class VariantG extends StatefulWidget {
  const VariantG({super.key, required this.pageScroll});

  final ScrollController pageScroll;

  @override
  State<VariantG> createState() => _VariantGState();
}

class _VariantGState extends State<VariantG> {
  final _stripKey = GlobalKey();

  /// Horizontal travel of the strip, in pixels.
  double _travel = 0;

  /// How much the whole strip is allowed to travel.
  double _travelRange = 0;

  @override
  void initState() {
    super.initState();
    widget.pageScroll.addListener(_onScroll);
    scheduleInitialProgress(_onScroll);
  }

  @override
  void didUpdateWidget(covariant VariantG oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageScroll != widget.pageScroll) {
      oldWidget.pageScroll.removeListener(_onScroll);
      widget.pageScroll.addListener(_onScroll);
    }
  }

  void _onScroll() {
    if (!widget.pageScroll.hasClients) return;
    final box = _stripKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;

    final top = box.localToGlobal(Offset.zero).dy;
    final viewport = widget.pageScroll.position.viewportDimension;
    // The strip is held still while it is inside the viewport, and the
    // vertical scroll inside that window becomes horizontal travel.
    final start = viewport * 0.15;
    final end = viewport * 0.85;
    final span = (end - start).clamp(1.0, double.infinity);
    final t = ((top - start) / span).clamp(0.0, 1.0);

    final value = t * _travelRange;
    if ((value - _travel).abs() > 0.5) {
      setState(() => _travel = value);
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
    final travel = reduce ? _travelRange * 0.5 : _travel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHead(title: 'Featured Projects'),
        const SizedBox(height: 8),
        Text(
          'Scroll down to run the strip.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: p.mutedText,
          ),
        ),
        const SizedBox(height: 36),
        // A tall runway so there is scroll distance to drive the strip.
        SizedBox(
          key: _stripKey,
          height: size == ProtoSize.phone ? 460 : 560,
          child: ClipRect(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Total width of every frame in the strip.
                final frameWidth = size == ProtoSize.phone ? 130.0 : 170.0;
                final frames = <Widget>[];
                for (final project in featured) {
                  frames.add(_ReelCard(project: project, width: frameWidth));
                  for (final shot in project.screens.take(3)) {
                    frames.add(_ShotFrame(path: shot, width: frameWidth));
                  }
                }
                final totalWidth =
                    frames.length * (frameWidth + 18) + constraints.maxWidth;
                final range = (totalWidth - constraints.maxWidth).clamp(
                  0.0,
                  double.infinity,
                );
                _travelRange = range;

                return Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: p.isDark
                                ? [
                                    const Color(0xFF141918),
                                    const Color(0xFF1C2322),
                                  ]
                                : [
                                    const Color(0xFFEDEFF0),
                                    const Color(0xFFE4E7E4),
                                  ],
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(child: const Vignette(strength: 0.20)),
                    // The sprocket rails top and bottom.
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 16,
                      child: _SprocketBand(color: p.isDark ? Colors.white : Colors.black),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 16,
                      child: _SprocketBand(color: p.isDark ? Colors.white : Colors.black),
                    ),
                    // The travelling strip.
                    Positioned(
                      top: 34,
                      bottom: 34,
                      left: 0,
                      child: RepaintBoundary(
                        child: Transform.translate(
                          offset: Offset(-travel, 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              for (final frame in frames) ...[
                                frame,
                                const SizedBox(width: 18),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Variant G · The Film Strip — one continuous reel of every project',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// The sprocket holes: a repeating band of small rectangles.
class _SprocketBand extends StatelessWidget {
  const _SprocketBand({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SprocketPainter(color: color),
      size: Size.infinite,
    );
  }
}

class _SprocketPainter extends CustomPainter {
  _SprocketPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withValues(alpha: 0.16);
    const gap = 26.0;
    for (var x = 8.0; x < size.width; x += gap) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 2, 12, size.height - 4),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SprocketPainter old) => old.color != color;
}

/// A title card: the real app capture as a film frame, with the project name
/// printed on the strip below it.
class _ReelCard extends StatelessWidget {
  const _ReelCard({required this.project, required this.width});

  final ProtoProject project;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final cover = project.cover;

    return SizedBox(
      width: width,
      child: AspectRatio(
        // Film frames are portrait, and so are the source captures.
        aspectRatio: 0.5,
        child: SoftShadow(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (cover == null)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          p.accent.withValues(alpha: 0.30),
                          p.accent.withValues(alpha: 0.08),
                        ],
                      ),
                    ),
                  )
                else
                  Image.network(
                    Uri.base.resolve(cover).toString(),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.accent.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        (p.isDark ? Colors.black : Colors.black).withValues(
                          alpha: 0.66,
                        ),
                      ],
                      stops: const [0.5, 1],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        project.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          height: 1.15,
                          shadows: const [
                            Shadow(color: Color(0x66000000), blurRadius: 8),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final tech in project.tech.take(2))
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tech,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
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
    );
  }
}

/// A real in-app screenshot, printed as a film frame.
class _ShotFrame extends StatelessWidget {
  const _ShotFrame({required this.path, required this.width});

  final String path;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);

    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: 0.5,
        child: SoftShadow(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.isDark ? const Color(0xFF232B29) : Colors.white,
              ),
              child: Padding(
                padding: const EdgeInsets.all(5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    Uri.base.resolve(path).toString(),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.accent.withValues(alpha: 0.16),
                      ),
                      child: Icon(
                        Icons.phone_iphone_rounded,
                        color: p.accentInk.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
/// Kept for parity with the math usage in the travel maths.
double variantGTravel(double t) => math.sin(t * math.pi);
