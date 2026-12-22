import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/models/project.dart';
import '../../core/models/project_link.dart';
import '../../core/models/localized_text.dart';
import '../../core/models/project_videos.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';
import '../../core/utils/open_link.dart';
import '../../l10n/app_localizations.dart';
import '../sections/footer_section.dart';
import '../widgets/brand_icon.dart';
import '../widgets/contact_band.dart';
import '../widgets/device_capture.dart';
import '../widgets/nav_bar.dart';
import '../widgets/page_title.dart';
import '../widgets/project_facts_strip.dart';
import '../widgets/project_narrative.dart';
import '../widgets/project_notes_accordion.dart';
import '../widgets/project_related_work.dart';
import '../widgets/project_stat_row.dart';
import '../widgets/project_walkthrough.dart';
import '../widgets/screens_viewer.dart';
import '../widgets/section_eyebrow.dart';
import '../widgets/store_badges.dart';
import '../widgets/tech_chip.dart';
import '../widgets/video_platform_picker.dart';

class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key, required this.slug, this.platform});

  final String slug;
  final VideoPlatform? platform;

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  final _scroll = ScrollController();

  /// The walkthrough's platform. The page keeps it, so the choice survives a
  /// change of layout — a phone turning into a desktop, for instance.
  VideoPlatform? _platform;

  @override
  void initState() {
    super.initState();
    _platform = widget.platform;
  }

  void _top() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = [...AppScope.of(context).content.projects]
      ..sort((a, b) => a.order.compareTo(b.order));
    final index = projects.indexWhere((p) => p.slug == widget.slug);
    final project = projects[index];
    final featured = [for (final p in projects) if (p.featured) p];
    final featuredIndex = featured.indexWhere((p) => p.slug == project.slug);
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final text = Theme.of(context).textTheme;
    final screen = ScreenSize.of(context);
    final desktop = screen == ScreenSize.desktop;
    final previous = projects[(index - 1 + projects.length) % projects.length];
    final next = projects[(index + 1) % projects.length];
    final platforms = <VideoPlatform>{
      for (final entry in project.videos.available) entry.$1,
      for (final link in project.links)
        if (link.type == ProjectLinkType.appStore)
          VideoPlatform.ios
        else if (link.type == ProjectLinkType.playStore)
          VideoPlatform.android,
    };
    final related = [
      for (final sibling in featured)
        if (sibling.slug != project.slug) sibling,
    ].take(3).toList();

    final topBar = Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: palette.surfaceBorder),
          ),
          child: BackButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/'),
            color: palette.text,
            style: IconButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 44),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              iconSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            l10n.featuredProjects,
            style: text.labelSmall?.copyWith(color: palette.mutedText),
          ),
        ),
        if (featuredIndex >= 0)
          // The pair is read as "one of six" in both languages, so it keeps its
          // own direction instead of flipping with the page.
          Directionality(
            key: const ValueKey('featured-counter'),
            textDirection: TextDirection.ltr,
            child: Text(
              '${(featuredIndex + 1).toString().padLeft(2, '0')} / '
              '${featured.length.toString().padLeft(2, '0')}',
              style: text.labelSmall?.copyWith(
                color: palette.accentInk,
                letterSpacing: 1.2,
              ),
            ),
          ),
      ],
    );

    final stage = _DeviceStage(
      project: project,
      heroTag: 'project-${project.slug}',
      onOpenViewer: (frame) => showScreensViewer(
        context,
        screens: project.screens,
        initialIndex: frame,
      ),
    );
    final narrative = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          project.title.of(locale),
          style: text.headlineLarge?.copyWith(fontSize: 36),
        ),
        const SizedBox(height: 10),
        Text(
          project.subtitle.of(locale),
          style: text.titleMedium?.copyWith(
            fontSize: 17,
            color: palette.mutedText,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          key: const ValueKey('project-quick-facts'),
          spacing: 8,
          runSpacing: 8,
          children: [
            // A project with no facts of its own keeps the platform and status
            // chips, so that information is not lost.
            if (project.facts.isEmpty) ...[
              for (final platform in platforms)
                TechChip(label: videoPlatformLabel(l10n, platform)),
              if (project.status case final status?)
                TechChip(label: status.of(locale)),
            ],
            for (final tech in project.tech) TechChip(label: tech),
          ],
        ),
        if (project.links.isNotEmpty) ...[
          const SizedBox(height: 18),
          StoreBadges(links: project.links),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final link in project.links.where(
                (link) =>
                    link.type == ProjectLinkType.github ||
                    link.type == ProjectLinkType.live,
              ))
                OutlinedButton.icon(
                  onPressed: () => openLink(link.url),
                  icon: link.type == ProjectLinkType.github
                      ? const BrandIcon(BrandMark.github, size: 18)
                      : const Icon(Icons.open_in_new),
                  label: Text(
                    link.type == ProjectLinkType.github
                        ? l10n.viewOnGitHub
                        : l10n.viewLive,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        _AtAGlance(project: project),
        const SizedBox(height: 32),
        SectionEyebrow(l10n.whatIOwned),
        const SizedBox(height: 18),
        ProjectNarrative(bullets: project.bullets),
        if (project.notes.isNotEmpty) ...[
          const SizedBox(height: 32),
          ProjectNotesAccordion(notes: project.notes),
        ],
        if (project.videos.primary != null ||
            project.videos.web != null ||
            project.additionalVideos.isNotEmpty) ...[
          const SizedBox(height: 32),
          SectionEyebrow(l10n.walkthrough),
          const SizedBox(height: 18),
          ProjectWalkthrough(
            project: project,
            platform: _platform,
            onPlatformChanged: (value) => setState(() => _platform = value),
          ),
        ],
        if (project.facts.isNotEmpty) ...[
          const SizedBox(height: 32),
          ProjectFactsStrip(facts: project.facts),
        ],
        if (related.isNotEmpty) ...[
          const SizedBox(height: 32),
          SectionEyebrow(l10n.relatedWork),
          const SizedBox(height: 18),
          ProjectRelatedWork(projects: related),
        ],
      ],
    );

    final stageColumn = stage;

    return PageTitle(
      title:
          '${project.title.of(locale)} — '
          '${AppScope.of(context).content.profile.pageTitleOf(locale)}',
      child: Scaffold(
        body: Stack(
          children: [
            CustomScrollView(
              controller: _scroll,
              key: ValueKey('project-scroll-${widget.slug}'),
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    math.max(24, (MediaQuery.sizeOf(context).width - 1200) / 2),
                    88,
                    math.max(24, (MediaQuery.sizeOf(context).width - 1200) / 2),
                    48,
                  ),
                  sliver: SliverList.list(
                    children: [
                      topBar,
                      const SizedBox(height: 28),
                      if (desktop)
                        _StickyColumns(
                          scroll: _scroll,
                          media: stageColumn,
                          details: narrative,
                        )
                      else ...[
                        stageColumn,
                        const SizedBox(height: 28),
                        narrative,
                      ],
                      const SizedBox(height: 24),
                      _Neighbours(
                        previous: previous,
                        next: next,
                      ),
                      const SizedBox(height: 48),
                      const ContactBand(),
                    ],
                  ),
                ),
                SliverToBoxAdapter(child: FooterSection(onBackToTop: _top)),
              ],
            ),
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: NavBar(
                onSectionTap: (section) =>
                    context.go('/?section=${section.name}'),
                onLogoTap: () => context.go('/?top=1'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The "At a glance" card: the summary and the short numbers.
class _AtAGlance extends StatelessWidget {
  const _AtAGlance({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.surfaceBorder),
        color: palette.surface,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionEyebrow(l10n.atAGlance),
          const SizedBox(height: 16),
          Text(
            project.summary.of(locale),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 16,
              height: 1.6,
              color: palette.text,
            ),
          ),
          if (project.stats.isNotEmpty) ...[
            const SizedBox(height: 18),
            ProjectStatRow(stats: project.stats),
          ],
        ],
      ),
    );
  }
}

/// The device stage and its rail: the app stays put while the story scrolls.
///
/// The stage shows one frame at a time. The frame list is the project's
/// screens, or its cover when it has none — never both, which would show the
/// same picture twice.
class _DeviceStage extends StatefulWidget {
  const _DeviceStage({
    required this.project,
    required this.heroTag,
    this.onOpenViewer,
  });

  final Project project;
  final String heroTag;

  /// Opens the full-screen viewer on the frame the device is showing.
  final void Function(int frame)? onOpenViewer;

  @override
  State<_DeviceStage> createState() => _DeviceStageState();
}

class _DeviceStageState extends State<_DeviceStage>
    with SingleTickerProviderStateMixin {
  /// The halo's breathe. It is created only when motion is allowed, so a
  /// reduced-motion page never starts a ticker.
  AnimationController? _breathe;

  final _thumbKeys = <int, GlobalKey>{};
  final _railScroll = ScrollController();
  int _frame = 0;
  bool _motionAllowed = false;
  bool _disposed = false;

  /// The distance between two thumbnails: the thumb plus its gap.
  static const _thumbStep = 56.0;

  List<_StageFrame> get _frames {
    if (widget.project.screens.isNotEmpty) {
      return [
        for (final screen in widget.project.screens)
          _StageFrame(src: screen.src, caption: screen.caption),
      ];
    }
    final cover = widget.project.cover;
    return cover == null ? const [] : [_StageFrame(src: cover)];
  }

  /// Whether the rail has more than one frame to switch between.
  bool get hasRail => _frames.length > 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final allowed = !MediaQuery.disableAnimationsOf(context);
    if (allowed == _motionAllowed) return;
    _motionAllowed = allowed;
    if (allowed) {
      _breathe ??= AnimationController(
        vsync: this,
        duration: const Duration(seconds: 6),
      );
      _breathe!.repeat(reverse: true);
    } else {
      _breathe?.stop();
      _breathe?.value = 1;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _breathe?.dispose();
    _railScroll.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == _frame) return;
    setState(() => _frame = index);
    // Bring the selected thumbnail into view in the rail. Only the rail
    // scrolls: the page must not jump.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_railScroll.hasClients) return;
      final position = _railScroll.position;
      final left = index * _thumbStep;
      final right = left + 46;
      final start = position.pixels;
      final end = start + position.viewportDimension;
      double? target;
      if (left < start) {
        target = left;
      } else if (right > end) {
        target = right - position.viewportDimension;
      }
      if (target == null) return;
      final clamped = target.clamp(0.0, position.maxScrollExtent);
      if (MediaQuery.disableAnimationsOf(context)) {
        position.jumpTo(clamped);
      } else {
        position.animateTo(
          clamped,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final l10n = AppLocalizations.of(context);
    final frames = _frames;
    final dark = theme.brightness == Brightness.dark;
    final title = widget.project.title.of(locale);
    if (frames.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF141817) : const Color(0xFFEDEFE9),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(vertical: 34),
        child: Center(child: DeviceCapture(src: null, title: title, width: 244)),
      );
    }

    final current = _frame < 0 ? 0 : math.min(_frame, frames.length - 1);
    final frame = frames[current];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF141817) : const Color(0xFFEDEFE9),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(vertical: 34),
          child: AnimatedBuilder(
            animation: _breathe ?? kAlwaysCompleteAnimation,
            builder: (context, child) {
              final t =
                  (_motionAllowed && !_disposed) ? (_breathe?.value ?? 1.0) : 1.0;
              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.accent.withValues(alpha: 0.20 + t * 0.10),
                      palette.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
                child: child,
              );
            },
            child: Center(
              child: DeviceCapture(
                src: frame.src,
                title: title,
                width: 244,
                hero: true,
                heroTag: widget.heroTag,
                onTap: widget.onOpenViewer == null || widget.project.screens.isEmpty
                    ? null
                    : () => widget.onOpenViewer!(current),
                semanticLabel: widget.project.screens.isEmpty
                    ? null
                    : l10n.screenshotOf(current + 1, frames.length),
                semanticButton: widget.project.screens.isNotEmpty,
              ),
            ),
          ),
        ),
        if (hasRail) ...[
          const SizedBox(height: 16),
          SizedBox(
            height: 46,
            child: ListView.builder(
              key: const ValueKey('device-rail'),
              controller: _railScroll,
              scrollDirection: Axis.horizontal,
              itemCount: frames.length,
              itemBuilder: (context, index) {
                final thumbKey = _thumbKeys.putIfAbsent(index, GlobalKey.new);
                return Padding(
                  padding: EdgeInsetsDirectional.only(
                    end: index == frames.length - 1 ? 0 : 10,
                  ),
                  child: _RailThumb(
                    key: thumbKey,
                    frame: frames[index],
                    selected: index == _frame,
                    label: l10n.showScreen(index + 1),
                    onTap: () => _select(index),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// One frame the stage can show.
class _StageFrame {
  const _StageFrame({required this.src, this.caption});

  final String src;
  final LocalizedText? caption;
}

/// A rail thumbnail: the frame it shows, with the selected one marked by a
/// thicker border as well as by colour.
class _RailThumb extends StatefulWidget {
  const _RailThumb({
    super.key,
    required this.frame,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final _StageFrame frame;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  State<_RailThumb> createState() => _RailThumbState();
}

class _RailThumbState extends State<_RailThumb> {
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final active = widget.selected || _focused;

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: Focus(
        focusNode: _focusNode,
        onFocusChange: (value) => setState(() => _focused = value),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(11),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              // The selected thumb is marked by a thicker border as well as
              // by colour, and a focused thumb shows the mint ring.
              border: Border.all(
                color: active ? palette.accentInk : palette.surfaceBorder,
                width: active ? 1.6 : 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.network(
                Uri.base.resolve(widget.frame.src).toString(),
                fit: BoxFit.cover,
                cacheWidth: (46 * ratio).round(),
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) =>
                    ColoredBox(color: palette.surface),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The previous and next project cards.
///
/// They push a new route instead of replacing the stack, so the browser's
/// Back returns to the project the reader came from.
class _Neighbours extends StatelessWidget {
  const _Neighbours({required this.previous, required this.next});

  final Project previous;
  final Project next;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final phone = ScreenSize.of(context) == ScreenSize.phone;

    Widget card({
      required Key key,
      required String label,
      required Project project,
      required IconData icon,
      required bool trailing,
    }) => Container(
      key: key,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.surfaceBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => context.push('/projects/${project.slug}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (!trailing) ...[
                  Icon(icon, size: 18, color: palette.accentInk),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          color: palette.mutedText,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        project.title.of(locale),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          color: palette.text,
                        ),
                      ),
                    ],
                  ),
                ),
                if (trailing) ...[
                  const SizedBox(width: 12),
                  Icon(icon, size: 18, color: palette.accentInk),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final previousCard = card(
      key: const ValueKey('previous-project'),
      label: l10n.previousProject,
      project: previous,
      icon: Icons.arrow_back_rounded,
      trailing: false,
    );
    final nextCard = card(
      key: const ValueKey('next-project'),
      label: l10n.nextProject,
      project: next,
      icon: Icons.arrow_forward_rounded,
      trailing: true,
    );

    if (phone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          previousCard,
          const SizedBox(height: 16),
          nextCard,
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: previousCard),
        const SizedBox(width: 16),
        Expanded(child: nextCard),
      ],
    );
  }
}

/// Scroll-derived pinning, bounded by the text column: no nested scroll view,
/// timer or animation. Short viewports retain access to the full media.
class _StickyColumns extends StatefulWidget {
  const _StickyColumns({
    required this.scroll,
    required this.media,
    required this.details,
  });

  final ScrollController scroll;
  final Widget media;
  final Widget details;

  @override
  State<_StickyColumns> createState() => _StickyColumnsState();
}

class _StickyColumnsState extends State<_StickyColumns> {
  final _row = GlobalKey();
  final _media = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Row(
      key: _row,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The offset must stay outside the fixed-size box: a box ignores clicks
        // on anything painted past its own edges.
        AnimatedBuilder(
          animation: widget.scroll,
          child: SizedBox(key: _media, width: 360, child: widget.media),
          builder: (context, child) {
            final row = _row.currentContext?.findRenderObject();
            final media = _media.currentContext?.findRenderObject();
            var offset = 0.0;
            if (row is RenderBox &&
                media is RenderBox &&
                row.hasSize &&
                media.hasSize) {
              final top = math.min(
                88.0,
                MediaQuery.sizeOf(context).height - media.size.height - 16,
              );
              final start = RenderAbstractViewport.of(
                row,
              ).getOffsetToReveal(row, 0).offset;
              offset = (widget.scroll.offset - start + top).clamp(
                0.0,
                math.max(0.0, row.size.height - media.size.height),
              );
            }
            return Transform.translate(
              offset: Offset(0, offset),
              child: child,
            );
          },
        ),
        const SizedBox(width: 48),
        Expanded(child: widget.details),
      ],
    );
  }
}
