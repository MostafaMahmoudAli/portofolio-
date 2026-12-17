import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/models/project.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/device_capture.dart';
import '../widgets/section_title.dart';
import '../widgets/tech_chip.dart';

/// Featured projects as a gallery wall: one wide horizontal band per
/// project, stacked vertically, the side alternating band to band.
///
/// Each band holds a portrait capture on a lit plate and the project's text
/// beside it, like a museum wall label. There is no video here at all: the
/// walkthrough lives on the project page, so the landing page never loads a
/// walkthrough file.
///
/// The section stays a sliver, so off-screen bands and their captures are
/// never built.
class FeaturedProjectsSection extends StatelessWidget {
  const FeaturedProjectsSection({super.key, this.headerKey});

  /// Put on the header, which always exists, so nav links can scroll to it.
  final Key? headerKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final featured = [
      ...AppScope.of(context).content.projects.where((p) => p.featured),
    ]..sort((a, b) => a.order.compareTo(b.order));

    return SliverPadding(
      // Same 1200 max content width as the other sections.
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: math.max(24, (width - 1200) / 2),
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              key: headerKey,
              padding: const EdgeInsetsDirectional.only(top: 96, bottom: 6),
              child: SectionTitle(
                l10n.featuredProjects,
                eyebrow: l10n.eyebrowProjects,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(top: 8, bottom: 48),
              child: Text(
                l10n.featuredProjectsIntro,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppPalette.of(context).mutedText,
                ),
              ),
            ),
          ),
          SliverList.builder(
            itemCount: featured.length,
            itemBuilder: (context, index) => _GalleryBand(
              project: featured[index],
              index: index,
              total: featured.length,
            ),
          ),
        ],
      ),
    );
  }
}

/// One band of the wall: a plate and a wall label, side by side on desktop
/// and tablet, stacked on a phone.
///
/// The band settles as it crosses the middle of the viewport: the whole row
/// fades and lifts, and the plate drifts further than the label. Under
/// reduced motion the band is flat, fully opaque, and never listens to the
/// scroll.
class _GalleryBand extends StatefulWidget {
  const _GalleryBand({
    required this.project,
    required this.index,
    required this.total,
  });

  final Project project;

  /// The band's position in the wall, used for the label's index number.
  final int index;

  final int total;

  @override
  State<_GalleryBand> createState() => _GalleryBandState();
}

class _GalleryBandState extends State<_GalleryBand> {
  /// Measured outside the band's own transform, so the parallax cannot feed
  /// back into the measurement.
  final _bandKey = GlobalKey();

  ScrollPosition? _position;
  double _progress = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) return;
    final position = Scrollable.maybeOf(context)?.position;
    if (position == null || position == _position) return;
    _position?.removeListener(_update);
    _position = position;
    position.addListener(_update);
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Without a first pass a band that is already on screen would sit at 25%
    // opacity until the first scroll.
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    if (!mounted) return;
    final position = _position;
    if (position == null) return;
    final next = _viewportProgress(position, _bandKey);
    if ((next - _progress).abs() <= 0.004) return;
    setState(() => _progress = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final project = widget.project;
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final progress = reduceMotion ? 0.5 : _progress;
    final settle = reduceMotion
        ? 1.0
        : Curves.easeOutCubic.transform(
            ((progress - 0.15) / 0.45).clamp(0.0, 1.0),
          );
    final opacity = reduceMotion
        ? 1.0
        : (0.25 + settle * 0.75).clamp(0.0, 1.0);
    final rowOffset = reduceMotion ? 0.0 : (1 - settle) * 28;
    final plateOffset = reduceMotion ? 0.0 : (0.5 - progress) * 40;
    final labelOffset = reduceMotion ? 0.0 : (0.5 - progress) * 16;

    final title = project.title.of(locale);
    final plate = DeviceCapture(
      src: project.cover,
      title: title,
      width: phone ? 210 : 230,
      hero: true,
      heroTag: 'project-${project.slug}',
    );
    final label = _WallLabel(project: project, index: widget.index);
    // The label keeps a margin on the side that faces the edge of the wall,
    // so the text never runs into it.
    final labelColumn = Padding(
      padding: EdgeInsetsDirectional.only(
        end: widget.index.isEven ? 48 : 0,
        start: widget.index.isEven ? 0 : 48,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: label,
      ),
    );

    final Widget content = phone
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: plate),
              const SizedBox(height: 24),
              Transform.translate(
                offset: Offset(0, labelOffset),
                child: label,
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // The sides alternate band to band. Because the row is
              // direction-aware, the alternation mirrors in Arabic: the plate
              // of an even band always leads on the start side.
              if (widget.index.isEven) ...[
                Expanded(
                  flex: 7,
                  child: Center(
                    child: Transform.translate(
                      offset: Offset(0, plateOffset),
                      child: plate,
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(flex: 4, child: labelColumn),
              ] else ...[
                Expanded(flex: 4, child: labelColumn),
                const SizedBox(width: 40),
                Expanded(
                  flex: 7,
                  child: Center(
                    child: Transform.translate(
                      offset: Offset(0, plateOffset),
                      child: plate,
                    ),
                  ),
                ),
              ],
            ],
          );

    return Padding(
      key: ValueKey('gallery-band-${project.slug}'),
      padding: EdgeInsetsDirectional.only(
        top: widget.index == 0
            ? 0
            : phone
            ? 48
            : 72,
      ),
      child: Semantics(
        button: true,
        label: l10n.openProject(title),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.push('/projects/${project.slug}'),
          child: Opacity(
            key: _bandKey,
            opacity: opacity,
            child: Transform.translate(
              offset: Offset(0, rowOffset),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// The text beside a plate, laid out like a museum wall label: index, title,
/// subtitle, summary, tech chips and status.
class _WallLabel extends StatelessWidget {
  const _WallLabel({required this.project, required this.index});

  final Project project;

  /// The zero-padded position of the project on the wall.
  final int index;

  /// At most four chips; the rest collapse into a "+N" chip.
  static const _maxChips = 4;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final chips = project.tech.take(_maxChips).toList();
    final extra = project.tech.length - chips.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 28, height: 2, color: palette.accentInk),
        const SizedBox(height: 12),
        Text(
          (index + 1).toString().padLeft(2, '0'),
          style: theme.textTheme.labelSmall?.copyWith(
            color: palette.accentInk,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          project.title.of(locale),
          style: theme.textTheme.headlineMedium?.copyWith(height: 1.1),
        ),
        const SizedBox(height: 10),
        Text(
          project.subtitle.of(locale),
          style: theme.textTheme.bodyMedium?.copyWith(color: palette.mutedText),
        ),
        const SizedBox(height: 16),
        Text(
          project.summary.of(locale),
          style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tech in chips) TechChip(label: tech),
            if (extra > 0) TechChip(label: '+$extra'),
          ],
        ),
        if (project.status case final status?) ...[
          const SizedBox(height: 18),
          Text(
            status.of(locale).toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 11,
              color: palette.accentInk.withValues(alpha: 0.85),
              letterSpacing: 1.2,
            ),
          ),
        ],
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => context.push('/projects/${project.slug}'),
          style: TextButton.styleFrom(
            foregroundColor: palette.accentInk,
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
            minimumSize: const Size(44, 44),
          ),
          child: Text(l10n.details),
        ),
      ],
    );
  }
}

/// Maps an element's position in the scroll to a 0..1 progress value.
///
/// 0 = the element is just entering from the bottom of the viewport,
/// 1 = it has scrolled fully past the top.
///
/// The value is derived from the scroll offset and the element's own layout
/// offset, never from its painted position: a scroll notification arrives
/// before the viewport has moved, so a painted position would be stale.
double _viewportProgress(ScrollPosition position, GlobalKey key) {
  if (!position.hasPixels) return 0;
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return 0;
  final viewport = RenderAbstractViewport.of(box);
  // The scroll offset at which the element sits at the top of the viewport.
  final reveal = viewport.getOffsetToReveal(box, 0).offset;
  final height = position.viewportDimension;
  final start = reveal - height;
  final span = height + box.size.height;
  return ((position.pixels - start) / span).clamp(0.0, 1.0);
}
