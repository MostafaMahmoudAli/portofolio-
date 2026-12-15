import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'data.dart';
import 'theme.dart';

/// When true, scroll-driven fades are pinned open, so a still capture shows
/// the whole design instead of only the part that has scrolled into view.
///
/// Set with `?capture=1` on the prototype URL.
bool captureMode = false;

/// Static film grain. Painted once into a tiny tile and repeated, so it costs
/// one texture, not one noise field per card.
class GrainOverlay extends StatelessWidget {
  const GrainOverlay({super.key, this.opacity = 0.035});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return IgnorePointer(
      child: CustomPaint(
        painter: _GrainPainter(
          opacity: p.isDark ? opacity : opacity * 0.7,
          seed: 7,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter({required this.opacity, required this.seed});

  final double opacity;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    // A sparse dot field reads as grain without becoming visual noise.
    final count = (size.width * size.height / 26).clamp(0, 5200).toInt();
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      final r = random.nextDouble() * 0.9 + 0.2;
      paint.color = (random.nextBool()
              ? Colors.black
              : Colors.white)
          .withValues(alpha: opacity * (0.4 + random.nextDouble() * 0.6));
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(_GrainPainter old) => old.opacity != opacity;
}

/// A soft mint key light blooming from one corner of the stage. This is the
/// "one light source" rule from film lighting applied to a web section.
class KeyLight extends StatelessWidget {
  const KeyLight({
    super.key,
    this.alignment = const Alignment(-0.8, 0.7),
    this.opacity = 0.16,
    this.radius = 0.85,
  });

  final Alignment alignment;
  final double opacity;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: alignment,
            radius: radius,
            colors: [
              p.accent.withValues(alpha: opacity),
              p.accent.withValues(alpha: opacity * 0.35),
              p.accent.withValues(alpha: 0),
            ],
            stops: const [0, 0.45, 1],
          ),
        ),
      ),
    );
  }
}

/// The project's poster still, with the video player removed. Falls back to a
/// designed typographic tile when the project has no media on disk.
///
/// The source files are PORTRAIT app captures (roughly 0.5 ratio), so a
/// landscape cover crop would destroy them. Portrait framing is the honest
/// presentation for this content.
class PosterStill extends StatelessWidget {
  static const _defaultRadius = BorderRadius.all(Radius.circular(18));

  const PosterStill({
    super.key,
    required this.project,
    this.fit = BoxFit.cover,
    this.borderRadius = _defaultRadius,
  });

  final ProtoProject project;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final cover = project.cover;

    return ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.isDark ? const Color(0xFF1E2423) : const Color(0xFFE9EBE7),
          borderRadius: borderRadius,
        ),
        child: cover == null
            ? TypeTile(project: project)
            : Image.network(
                Uri.base.resolve(cover).toString(),
                fit: fit,
                errorBuilder: (context, error, stack) =>
                    TypeTile(project: project),
                loadingBuilder: (context, child, progress) =>
                    // progress is null once the image has fully loaded.
                    progress == null ? child : TypeTile(project: project),
              ),
      ),
    );
  }
}

/// A real app capture shown as a device on a lit stage: a portrait image in a
/// slim bezel, with a soft contact shadow beneath it.
class StagedShot extends StatelessWidget {
  const StagedShot({
    super.key,
    required this.project,
    this.width = 220,
    this.bezel = true,
  });

  final ProtoProject project;
  final double width;

  /// When false the raw capture is shown with no device frame.
  final bool bezel;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final cover = project.cover;
    final image = cover == null
        ? TypeTile(project: project)
        : Image.network(
            Uri.base.resolve(cover).toString(),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => TypeTile(project: project),
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : TypeTile(project: project),
          );

    final framed = bezel
        ? Container(
            width: width,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: p.isDark ? const Color(0xFF262E2C) : Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: p.isDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : Colors.black.withValues(alpha: 0.09),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: p.isDark ? 0.5 : 0.14,
                  ),
                  blurRadius: 34,
                  spreadRadius: -10,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(aspectRatio: 0.5, child: image),
            ),
          )
        : SizedBox(
            width: width,
            child: AspectRatio(
              aspectRatio: 0.5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: image,
              ),
            ),
          );

    return framed;
  }
}

/// The designed fallback for projects with no media: a soft mint field with
/// the title set large, so the tile reads as intentional rather than broken.
class TypeTile extends StatelessWidget {
  const TypeTile({super.key, required this.project});

  final ProtoProject project;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final initials = project.title
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.isDark
              ? [
                  p.accent.withValues(alpha: 0.16),
                  p.accent.withValues(alpha: 0.05),
                  const Color(0xFF1E2423),
                ]
              : [
                  p.accent.withValues(alpha: 0.26),
                  p.accent.withValues(alpha: 0.10),
                  const Color(0xFFEFF1EC),
                ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              bottom: -14,
              child: Text(
                initials,
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 96,
                  height: 1,
                  color: p.accent.withValues(alpha: p.isDark ? 0.22 : 0.34),
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Text(
                project.title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: p.text,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A soft, wide-spread shadow. Depth without a hard edge.
class SoftShadow extends StatelessWidget {
  const SoftShadow({
    super.key,
    required this.child,
    this.elevation = 0,
    this.tint,
  });

  final Widget child;
  final double elevation;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:
                tint ??
                (p.isDark
                    ? const Color(0x40000000)
                    : const Color(0x1A23272A)),
            blurRadius: 24 + elevation * 26,
            spreadRadius: elevation * 6,
            offset: Offset(0, 6 + elevation * 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Frosted surface used sparingly. BackdropFilter is expensive on Flutter Web,
/// so only ONE blurred layer is ever on screen at a time.
class FrostedSurface extends StatelessWidget {
  const FrostedSurface({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: p.surfaceBorder),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class TechChip extends StatelessWidget {
  const TechChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 10, 5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.mutedText,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

/// The eyebrow + heading treatment, matching the real SectionTitle.
class SectionHead extends StatelessWidget {
  const SectionHead({
    super.key,
    required this.title,
    this.eyebrow = 'SELECTED WORK',
  });

  final String title;
  final String eyebrow;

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
            SizedBox(width: 32, child: Divider(color: p.accentInk, thickness: 1)),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                eyebrow,
                style: theme.textTheme.labelSmall?.copyWith(color: p.accentInk),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(title, style: theme.textTheme.headlineLarge),
      ],
    );
  }
}

/// Breakpoints copied from the real app (lib/core/utils/breakpoints.dart).
enum ProtoSize { phone, tablet, desktop }

ProtoSize sizeOf(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w < 600) return ProtoSize.phone;
  if (w <= 1024) return ProtoSize.tablet;
  return ProtoSize.desktop;
}

/// Maps an element's viewport position to a 0..1 progress value.
///
/// 0 = the element is just entering from the bottom of the viewport.
/// 1 = it has scrolled fully past the top. Used by every scroll-driven
/// variant so the motion all shares one mental model.
double viewportProgress(ScrollController controller, GlobalKey key) {
  if (!controller.hasClients) return 0;
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return 0;
  final top = box.localToGlobal(Offset.zero).dy;
  final viewport = controller.position.viewportDimension;
  return ((viewport - top) / (viewport + box.size.height)).clamp(0.0, 1.0);
}

/// Schedules one progress pass after the next layout, so a scroll-driven
/// variant has a correct starting position on its very first frame
/// (without this, everything starts at progress 0 and stays invisible).
void scheduleInitialProgress(VoidCallback update) {
  WidgetsBinding.instance.addPostFrameCallback((_) => update());
}

/// A soft darkening at the edges of a stage: the cinematic vignette. Kept
/// very light so it never fights the "no harsh contrast" rule.
class Vignette extends StatelessWidget {
  const Vignette({super.key, this.strength = 0.16});

  final double strength;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            radius: 0.95,
            colors: [
              Colors.transparent,
              (p.isDark ? Colors.black : Colors.black).withValues(
                alpha: strength,
              ),
            ],
            stops: const [0.55, 1],
          ),
        ),
      ),
    );
  }
}

/// The film-strip sprocket holes down the left and right edges of a frame.
class SprocketRail extends StatelessWidget {
  const SprocketRail({super.key, required this.height, this.count = 9});

  final double height;
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return SizedBox(
      width: 18,
      height: height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              width: 9,
              height: 14,
              decoration: BoxDecoration(
                color: p.isDark
                    ? Colors.white.withValues(alpha: 0.10)
                    : Colors.black.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

/// A phone-shaped mockup frame for real in-app screenshots. A light bezel with
/// a soft shadow, so a screenshot reads as a device, not a bare rectangle.
class DeviceShot extends StatelessWidget {
  const DeviceShot({
    super.key,
    required this.path,
    this.width = 170,
    this.caption,
  });

  final String path;
  final double width;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SoftShadow(
          child: Container(
            width: width,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: p.isDark ? const Color(0xFF2A3230) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: p.isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.10),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: AspectRatio(
                aspectRatio: 9 / 19,
                child: Image.network(
                  Uri.base.resolve(path).toString(),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.14),
                    ),
                    child: Center(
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
        if (caption != null) ...[
          const SizedBox(height: 8),
          Text(
            caption!,
            style: theme.textTheme.labelSmall?.copyWith(fontSize: 11),
          ),
        ],
      ],
    );
  }
}

/// A single soft-focus "plate" used by the gallery direction: a wide image
/// with a blurred copy behind it, so the edge of the image feels like depth
/// rather than a hard cut.
class DepthPlate extends StatelessWidget {
  const DepthPlate({
    super.key,
    required this.child,
    this.depth = 0.16,
    this.radius = 24,
  });

  final Widget child;
  final double depth;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: (p.isDark ? Colors.black : Colors.black).withValues(
              alpha: p.isDark ? 0.45 : 0.10,
            ),
            blurRadius: 40,
            spreadRadius: -6,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: child,
      ),
    );
  }
}
