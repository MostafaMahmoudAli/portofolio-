import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_scope.dart';
import '../../core/models/project.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/project_poster.dart';
import '../widgets/section_title.dart';
import '../widgets/tech_chip.dart';

/// Featured projects as a 3D depth stack: one project faces the viewer in
/// the centre while the others recede behind it in a coverflow fan.
///
/// The stage shows poster stills only. There is no video player and no
/// platform picker here, so the landing page never downloads a walkthrough
/// video; the showcase lives on the project page.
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
              // 40 px of air before the stage, as the design asks for.
              padding: const EdgeInsetsDirectional.only(top: 96, bottom: 40),
              child: SectionTitle(
                l10n.featuredProjects,
                eyebrow: l10n.eyebrowProjects,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 32),
              child: _DepthStack(projects: featured),
            ),
          ),
        ],
      ),
    );
  }
}

/// The stage geometry for one breakpoint.
///
/// The stage height covers the cards, the 16 px gap and the 48 px control
/// row, so the card is always the stage minus 64 px.
class _StageGeometry {
  const _StageGeometry({
    required this.stageHeight,
    required this.cardWidth,
    required this.cardHeight,
    required this.spreadStep,
  });

  factory _StageGeometry.of(ScreenSize screen) => switch (screen) {
    ScreenSize.phone => const _StageGeometry(
      stageHeight: 364,
      cardWidth: 200,
      cardHeight: 300,
      spreadStep: 86,
    ),
    ScreenSize.tablet => const _StageGeometry(
      stageHeight: 420,
      cardWidth: 280,
      cardHeight: 356,
      spreadStep: 125,
    ),
    ScreenSize.desktop => const _StageGeometry(
      stageHeight: 450,
      cardWidth: 340,
      cardHeight: 386,
      spreadStep: 148,
    ),
  };

  final double stageHeight;
  final double cardWidth;
  final double cardHeight;

  /// The horizontal distance between two neighbouring cards in the fan.
  final double spreadStep;
}

/// The stage: a mint haze, a fan of cards and the control row underneath.
///
/// One controller drives the stack transition and one drives the idle float;
/// the position of every card is recomputed from the fractional position of
/// the whole stack, so the fan really animates instead of jumping.
class _DepthStack extends StatefulWidget {
  const _DepthStack({required this.projects});

  final List<Project> projects;

  @override
  State<_DepthStack> createState() => _DepthStackState();
}

class _DepthStackState extends State<_DepthStack> with TickerProviderStateMixin {
  static const _transitionDuration = Duration(milliseconds: 620);
  static const _floatDuration = Duration(seconds: 6);

  /// Cards further back than this are not drawn at all.
  static const _depthLimit = 3;

  /// The selected project. The counter and the dots follow it immediately.
  int _index = 0;

  /// The fractional position of the stack, in project units.
  double _from = 0;
  double _to = 0;

  bool _reduceMotion = false;

  late final AnimationController _transition = AnimationController(
    vsync: this,
    duration: _transitionDuration,
  );

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: _floatDuration,
    value: 0.5,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Read the inherited flag here and never in initState: the MediaQuery is
    // not available yet when the state is created.
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _transition.duration = _reduceMotion ? Duration.zero : _transitionDuration;
    if (_reduceMotion) {
      if (_float.isAnimating) _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _transition.dispose();
    _float.dispose();
    super.dispose();
  }

  /// Where the stack sits right now, in project units.
  double get _position {
    if (_reduceMotion) return _to;
    final t = Curves.easeOutCubic.transform(_transition.value);
    return _from + (_to - _from) * t;
  }

  /// The signed distance of a card from the focused one.
  ///
  /// The plan wraps the distance into the shorter arc around the stack. The
  /// position keeps counting past the last project, so the wrap is done with
  /// a modulo, which lands on the same value as the plain rule for every
  /// distance the plan describes.
  double _relativeTo(double position, int index, int count) {
    if (count == 0) return 0;
    final half = count / 2;
    return (index - position + half) % count - half;
  }

  void _goTo(int target) {
    final count = widget.projects.length;
    if (count == 0 || target == _index || _transition.isAnimating) return;
    // The shortest way round: from the last project to the first is one step
    // forward, not five steps back.
    var delta = target - _index;
    if (delta > count / 2) delta -= count;
    if (delta < -count / 2) delta += count;
    setState(() {
      _index = target;
      if (_reduceMotion) {
        _to += delta;
        _from = _to;
      } else {
        _from = _to;
        _to += delta;
      }
    });
    if (!_reduceMotion) _transition.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final geometry = _StageGeometry.of(ScreenSize.of(context));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final count = widget.projects.length;

    // One card widget per project, built once per transition. The animated
    // frames only rebuild the transform, never the card contents.
    final cards = <Widget>[
      for (var i = 0; i < count; i++)
        _buildCard(i, count, rtl, geometry),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          key: const ValueKey('featured-stage'),
          height: geometry.stageHeight,
          child: Column(
            children: [
              SizedBox(
                height: geometry.cardHeight,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(child: _DepthHaze()),
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _transition,
                        builder: (context, _) => _buildStack(cards, count),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: _StackControls(
                  index: _index,
                  total: count,
                  titles: [
                    for (final project in widget.projects)
                      project.title.of(Localizations.localeOf(context)),
                  ],
                  rtl: rtl,
                  interactiveDots: ScreenSize.of(context) != ScreenSize.phone,
                  onPrev: () => _goTo((_index - 1 + count) % count),
                  onNext: () => _goTo((_index + 1) % count),
                  onPick: _goTo,
                ),
              ),
            ],
          ),
        ),
        // The proof line of the active project, one row below the stage.
        _StackCaption(project: count == 0 ? null : widget.projects[_index]),
      ],
    );
  }

  /// One card: the card contents are static, so only the transform is
  /// rebuilt on every animated frame.
  Widget _buildCard(
    int index,
    int count,
    bool rtl,
    _StageGeometry geometry,
  ) {
    final card = AnimatedBuilder(
      animation: _transition,
      child: _DepthCard(
        key: ValueKey('featured-card-${widget.projects[index].slug}'),
        project: widget.projects[index],
        active: index == _index,
        width: geometry.cardWidth,
        height: geometry.cardHeight,
        onTap: () => _activate(index),
      ),
      builder: (context, child) {
        final t = Curves.easeOutCubic.transform(_transition.value);
        final position = _from + (_to - _from) * t;
        final rel = _relativeTo(position, index, count);
        final depth = rel.abs();
        // A flat stack under reduced motion: no 3D rotation, and the cards
        // keep their place instead of sliding.
        final rotateY = _reduceMotion ? 0.0 : -rel * 13.0 * (rtl ? -1 : 1);
        final scale = 1 - depth * 0.08;
        final opacity = ((1 - depth * 0.22) * (3 - depth).clamp(0.0, 1.0))
            .clamp(0.0, 1.0);
        final offset = rel * geometry.spreadStep * (rtl ? -1 : 1);
        return Transform.translate(
          offset: Offset(offset, 0),
          child: Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(rotateY * math.pi / 180)
              ..scaleByDouble(scale, scale, 1, 1),
            alignment: Alignment.center,
            child: Opacity(opacity: opacity, child: child),
          ),
        );
      },
    );

    // The focused card breathes very slightly, so the stage is never dead.
    if (index != _index || _reduceMotion) return card;
    return AnimatedBuilder(
      animation: _float,
      child: card,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, (_float.value - 0.5) * 8),
        child: child,
      ),
    );
  }

  /// The fan, painted back to front so the focused card is on top.
  Widget _buildStack(List<Widget> cards, int count) {
    final position = _position;
    final entries = <({int index, double depth})>[];
    for (var i = 0; i < count; i++) {
      final depth = _relativeTo(position, i, count).abs();
      if (depth < _depthLimit) entries.add((index: i, depth: depth));
    }
    // Deepest first: the focused card is painted last and stays on top of
    // every other card.
    entries.sort((a, b) {
      final byDepth = b.depth.compareTo(a.depth);
      if (byDepth != 0) return byDepth;
      return b.index.compareTo(a.index);
    });
    return Stack(
      alignment: Alignment.center,
      children: [for (final entry in entries) cards[entry.index]],
    );
  }

  /// The active card opens the project, a side card comes to the centre.
  void _activate(int index) {
    if (index == _index) {
      context.go('/projects/${widget.projects[index].slug}');
      return;
    }
    _goTo(index);
  }
}

/// The control row: the previous chevron, the dots, the next chevron and
/// the counter.
class _StackControls extends StatelessWidget {
  const _StackControls({
    required this.index,
    required this.total,
    required this.titles,
    required this.rtl,
    required this.interactiveDots,
    required this.onPrev,
    required this.onNext,
    required this.onPick,
  });

  final int index;
  final int total;
  final List<String> titles;
  final bool rtl;

  /// Six 44 px dot targets do not fit beside the chevrons on a phone, so the
  /// dots are decorative there.
  final bool interactiveDots;

  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _StackChevron(
          focusKey: const ValueKey('featured-prev-focus'),
          icon: rtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
          label: l10n.previousProject,
          onTap: onPrev,
        ),
        const SizedBox(width: 20),
        if (interactiveDots)
          for (var i = 0; i < total; i++)
            _StackDot(
              index: i,
              active: i == index,
              label: titles[i],
              onTap: () => onPick(i),
            )
        else
          ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < total; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _DotMark(
                      key: ValueKey('featured-dot-$i'),
                      active: i == index,
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(width: 20),
        _StackChevron(
          focusKey: const ValueKey('featured-next-focus'),
          icon: rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
          label: l10n.nextProject,
          onTap: onNext,
        ),
        const SizedBox(width: 20),
        // The counter gives way when the row runs out of room, so the
        // chevrons and the dots keep their touch targets.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: _StackCounter(index: index, total: total),
          ),
        ),
      ],
    );
  }
}

/// The proof line of the active project, under the stage.
///
/// The card keeps the anatomy the design asks for — capture, title, subtitle
/// and chips — so the impact line lives here instead, one row below the
/// controls, and follows the active card.
class _StackCaption extends StatelessWidget {
  const _StackCaption({required this.project});

  final Project? project;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final locale = Localizations.localeOf(context);
    final impact = project?.impact;
    // The row keeps its height whatever the project, so switching cards never
    // moves the rest of the page.
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 18),
      child: SizedBox(
        height: 44,
        child: Center(
          child: Text(
            impact?.of(locale) ?? '',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: palette.accentInk),
          ),
        ),
      ),
    );
  }
}

/// The `01 / 06` counter.
class _StackCounter extends StatelessWidget {
  const _StackCounter({required this.index, required this.total});

  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    return Semantics(
      label: l10n.projectPosition(index + 1, total),
      excludeSemantics: true,
      child: // The counter is a number pair, so it reads the same way in
      // every language.
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '${(index + 1).toString().padLeft(2, '0')} / '
            '${total.toString().padLeft(2, '0')}',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: palette.mutedText,
              letterSpacing: 1.2,
            ),
          ),
        ),
    );
  }
}

/// One pill of the dot indicator.
class _DotMark extends StatelessWidget {
  const _DotMark({super.key, required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      width: active ? 26 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? palette.accentInk : palette.surfaceBorder,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

/// A dot that can be picked, with a 44 px target and a mint focus ring.
class _StackDot extends StatelessWidget {
  const _StackDot({
    required this.index,
    required this.active,
    required this.label,
    required this.onTap,
  });

  final int index;
  final bool active;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return _FocusableControl(
      focusKey: ValueKey('featured-dot-focus-$index'),
      semanticLabel: label,
      onTap: onTap,
      builder: (context, focused, hovered) {
        final mark = _DotMark(
          key: ValueKey('featured-dot-$index'),
          active: active,
        );
        if (!focused) {
          return SizedBox(width: 44, height: 44, child: Center(child: mark));
        }
        return SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: DecoratedBox(
              key: ValueKey('featured-dot-ring-$index'),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: palette.accentInk, width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: mark,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A round chevron with a hairline border, a hover tint and a mint focus
/// ring.
class _StackChevron extends StatelessWidget {
  const _StackChevron({
    required this.focusKey,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Key focusKey;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return _FocusableControl(
      focusKey: focusKey,
      semanticLabel: label,
      onTap: onTap,
      builder: (context, focused, hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: focused || hovered
                ? palette.accentInk
                : palette.text.withValues(alpha: 0.28),
            width: focused ? 2 : 1,
          ),
        ),
        child: Icon(icon, size: 22, color: palette.text),
      ),
    );
  }
}

/// A control that can be focused, hovered and tapped.
///
/// The focus state is reported to the builder so the control can draw its own
/// mint ring: the theme focus colour alone is too faint to see.
class _FocusableControl extends StatefulWidget {
  const _FocusableControl({
    required this.focusKey,
    required this.builder,
    required this.onTap,
    this.semanticLabel,
  });

  final Key focusKey;
  final Widget Function(BuildContext context, bool focused, bool hovered)
  builder;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  State<_FocusableControl> createState() => _FocusableControlState();
}

class _FocusableControlState extends State<_FocusableControl> {
  final FocusNode _focus = FocusNode();
  bool _focused = false;
  bool _hovered = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget child = widget.builder(context, _focused, _hovered);
    child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _focus.requestFocus();
        widget.onTap();
      },
      child: child,
    );
    child = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: child,
    );
    child = Focus(
      key: widget.focusKey,
      focusNode: _focus,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: child,
    );
    if (widget.semanticLabel case final label?) {
      child = Semantics(button: true, label: label, child: child);
    }
    return child;
  }
}

/// One card in the fan: the capture, the scrim over its lower part and the
/// title, subtitle and chips.
class _DepthCard extends StatefulWidget {
  const _DepthCard({
    super.key,
    required this.project,
    required this.active,
    required this.width,
    required this.height,
    required this.onTap,
  });

  final Project project;
  final bool active;
  final double width;
  final double height;
  final VoidCallback onTap;

  @override
  State<_DepthCard> createState() => _DepthCardState();
}

class _DepthCardState extends State<_DepthCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final project = widget.project;
    final active = widget.active;
    final title = project.title.of(locale);

    // The poster is the flight shuttle of the Hero, so it must stay static.
    final poster = ProjectPoster(
      path: project.cover,
      fallback: _DesignedFallback(
        key: ValueKey('featured-fallback-${project.slug}'),
        title: title,
      ),
    );
    final capture = active && !MediaQuery.disableAnimationsOf(context)
        ? Hero(
            tag: 'project-${project.slug}',
            flightShuttleBuilder:
                (context, animation, direction, from, to) => poster,
            child: poster,
          )
        : poster;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          // A long Arabic title needs four lines on the phone; the cap keeps
          // the text block inside the card.
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleLarge?.copyWith(
            height: 1.15,
            color: palette.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          project.subtitle.of(locale),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(color: palette.mutedText),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            // One chip fits per row on the phone, so two keep most of the
            // capture in sight; the wider cards have room for more.
            for (final tech in project.tech.take(switch (ScreenSize.of(
              context,
            )) {
              ScreenSize.phone => 2,
              ScreenSize.tablet => 3,
              ScreenSize.desktop => 4,
            }))
              TechChip(label: tech),
          ],
        ),
      ],
    );

    return Semantics(
      button: true,
      // The active card opens the project; a side card only comes forward.
      label: active ? l10n.openProject(title) : title,
      excludeSemantics: true,
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: dark
                        ? const Color(0x40000000)
                        : const Color(0x1A23272A),
                    blurRadius: active ? 50 : 24,
                    spreadRadius: active ? 6 : 0,
                    offset: Offset(0, active ? 12 : 6),
                  ),
                  if (_focused)
                    BoxShadow(
                      color: palette.accentInk.withValues(alpha: 0.45),
                      blurRadius: 18,
                    ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: dark ? const Color(0xFF1A201F) : Colors.white,
                    border: Border.all(
                      color: _focused || active
                          ? palette.accentInk
                          : palette.surfaceBorder,
                      width: _focused ? 2 : (active ? 1.5 : 1),
                    ),
                  ),
                  child: SizedBox(
                    width: widget.width,
                    height: widget.height,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        capture,
                        // The scrim belongs to the text block, not to the card
                        // height: it is at full strength before the title
                        // starts, so any capture stays 4.5:1 under the text.
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: dark
                                    ? const [
                                        Color(0x000B0F0E),
                                        Color(0xE60B0F0E),
                                      ]
                                    : const [
                                        Color(0x00FFFFFF),
                                        Color(0xE6FFFFFF),
                                      ],
                                stops: const [0, 0.22],
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                16,
                                48,
                                16,
                                16,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: text,
                              ),
                            ),
                          ),
                        ),
                      ],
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

/// The designed stand-in for a project with no media on disk: a soft mint
/// field with the initials ghosted into it.
///
/// The card already prints the title, so the tile leaves it out.
class _DesignedFallback extends StatelessWidget {
  const _DesignedFallback({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final initials = title
        .split(' ')
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  palette.accent.withValues(alpha: 0.16),
                  palette.accent.withValues(alpha: 0.05),
                  palette.background,
                ]
              : [
                  palette.accent.withValues(alpha: 0.26),
                  palette.accent.withValues(alpha: 0.10),
                  palette.background,
                ],
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 20,
            bottom: -14,
            child: Text(
              initials,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontSize: 96,
                height: 1,
                color: palette.accent.withValues(alpha: dark ? 0.22 : 0.34),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The mint haze behind the stack: two soft blobs drifting on independent
/// phases.
class _DepthHaze extends StatefulWidget {
  const _DepthHaze();

  @override
  State<_DepthHaze> createState() => _DepthHazeState();
}

class _DepthHazeState extends State<_DepthHaze>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 18),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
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
    final palette = AppPalette.of(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            painter: _HazePainter(t: _controller.value, color: palette.accent),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _HazePainter extends CustomPainter {
  const _HazePainter({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = t * 2 * math.pi;
    final c1 = Offset(
      size.width * (0.30 + 0.06 * math.sin(angle)),
      size.height * (0.35 + 0.05 * math.cos(angle)),
    );
    // Whole-number multiples of the angle, so the loop closes without the
    // second blob jumping when it restarts.
    final c2 = Offset(
      size.width * (0.72 + 0.05 * math.cos(angle * 2)),
      size.height * (0.62 + 0.05 * math.sin(angle * 3)),
    );

    void blob(Offset center, double radius, double alpha) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    blob(c1, size.shortestSide * 0.55, 0.16);
    blob(c2, size.shortestSide * 0.42, 0.10);
  }

  @override
  bool shouldRepaint(_HazePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.color != color;
}
