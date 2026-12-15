import 'package:flutter/material.dart';

import 'data.dart';
import 'detail_widgets.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT L — The Segmented Deep Dive.
///
/// The detail page as a workspace: a sticky sub-header of tabs, and one panel
/// at a time. Instead of a very long scroll, the page is divided into
/// Overview, Screens, Video, Stack and Impact.
///
/// Layout: a sticky tab bar under the top bar, then a single panel that
/// swaps in place with a cross-fade and a short rise.
///
/// Mood: precise and instrument-like. Tight rhythm, hairline dividers, a
/// mint indicator that slides between tabs.
class VariantL extends StatefulWidget {
  const VariantL({super.key});

  @override
  State<VariantL> createState() => _VariantLState();
}

class _VariantLState extends State<VariantL> {
  static final _project = featured[0];

  static const _tabs = ['Overview', 'Screens', 'Video', 'Stack', 'Impact'];

  int _index = 0;

  final _tabKeys = List.generate(_tabs.length, (_) => GlobalKey());

  /// Where the sliding indicator sits, measured from the tab row.
  double _indicatorLeft = 0;
  double _indicatorWidth = 0;
  bool _measured = false;

  void _measure() {
    final boxes = _tabKeys
        .map((key) => key.currentContext?.findRenderObject())
        .whereType<RenderBox>()
        .toList();
    if (boxes.length < _tabs.length) return;
    final origin = boxes.first.localToGlobal(Offset.zero);
    final active = boxes[_index];
    final left = active.localToGlobal(Offset.zero).dx - origin.dx;
    final width = active.size.width;
    if ((left - _indicatorLeft).abs() < 0.5 &&
        (width - _indicatorWidth).abs() < 0.5 &&
        _measured) {
      return;
    }
    setState(() {
      _indicatorLeft = left;
      _indicatorWidth = width;
      _measured = true;
    });
  }

  @override
  void initState() {
    super.initState();
    // Measure the tab row once it has laid out, so the indicator starts in
    // the right place instead of sliding in from zero.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final size = sizeOf(context);
    final isPhone = size == ProtoSize.phone;
    final project = _project;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DetailTopBar(index: 0, total: featured.length),
        const SizedBox(height: 20),

        // ── The tab bar ──────────────────────────────────────────────────
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: p.surfaceBorder)),
          ),
          child: Stack(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < _tabs.length; i++)
                      GestureDetector(
                        key: _tabKeys[i],
                        onTap: () {
                          setState(() => _index = i);
                          WidgetsBinding.instance.addPostFrameCallback(
                            (_) => _measure(),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Text(
                            _tabs[i],
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              color: i == _index ? p.text : p.mutedText,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // The indicator slides between tabs.
              PositionedDirectional(
                bottom: 0,
                start: _indicatorLeft,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: _measured ? _indicatorWidth : 0,
                  height: 2,
                  color: p.accentInk,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // ── The panel ────────────────────────────────────────────────────
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_index),
            child: switch (_index) {
              0 => _Overview(project: project, phone: isPhone),
              1 => _ScreensPanel(project: project),
              2 => _VideoPanel(project: project),
              3 => _StackPanel(project: project),
              _ => _ImpactPanel(project: project),
            },
          ),
        ),
        const SizedBox(height: 40),
        Text(
          'Variant L · The Segmented Deep Dive — one panel at a time, no long '
          'scroll',
          style: theme.textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.project, required this.phone});

  final ProtoProject project;
  final bool phone;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          project.title,
          style: theme.textTheme.headlineLarge?.copyWith(fontSize: 34),
        ),
        const SizedBox(height: 8),
        Text(
          project.subtitle,
          style: theme.textTheme.titleMedium?.copyWith(
            color: p.mutedText,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          project.summary,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontSize: 16,
            height: 1.6,
          ),
        ),
      ],
    );

    final shot = Center(child: StagedShot(project: project, width: 220));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (phone) ...[
          head,
          const SizedBox(height: 24),
          shot,
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: head),
              const SizedBox(width: 40),
              shot,
            ],
          ),
        const SizedBox(height: 32),
        FactsRow(facts: project.facts),
        const SizedBox(height: 30),
        const SectionLabel(text: 'The work'),
        const SizedBox(height: 18),
        NarrativeList(bullets: project.bullets, size: 16),
      ],
    );
  }
}

class _ScreensPanel extends StatelessWidget {
  const _ScreensPanel({required this.project});

  final ProtoProject project;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Screens',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'Real in-app captures. Tap any frame to open it full screen.',
          style: theme.textTheme.bodyMedium?.copyWith(color: p.mutedText),
        ),
        const SizedBox(height: 24),
        if (project.screens.isEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.surfaceBorder),
            ),
            child: const Padding(
              padding: EdgeInsets.all(28),
              child: TypeTileFallback(),
            ),
          )
        else
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              for (var i = 0; i < project.screens.length; i++)
                DeviceShot(
                  path: project.screens[i],
                  width: 150,
                  caption: 'Screen ${(i + 1).toString().padLeft(2, '0')}',
                ),
            ],
          ),
      ],
    );
  }
}

class _VideoPanel extends StatelessWidget {
  const _VideoPanel({required this.project});

  final ProtoProject project;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Proto.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Video', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'The walkthrough, plus the additional recordings for this project.',
          style: theme.textTheme.bodyMedium?.copyWith(color: p.mutedText),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: PlayerPanel(
            project: project,
            caption: project.videoCaption,
          ),
        ),
      ],
    );
  }
}

class _StackPanel extends StatelessWidget {
  const _StackPanel({required this.project});

  final ProtoProject project;

  static const _groups = [
    (
      'State & architecture',
      'BLoC / Cubit · Clean Architecture · get_it · go_router · Freezed',
      'State lives in Cubits; the domain layer never sees a widget.',
    ),
    (
      'Networking',
      'Dio · SSE streaming · REST APIs · OAuth 2.0 / JWT · Talker',
      'A custom SSE client handles cancellation and reconnection.',
    ),
    (
      'Persistence',
      'SQLite · Firestore · secure storage · offline-first sync',
      'Offline data is the source of truth; the network reconciles it.',
    ),
    (
      'Device & platform',
      'Platform channels · Firebase · biometrics · root detection · Maps',
      'Native work is isolated behind channels, not spread through the app.',
    ),
    (
      'Testing & release',
      'flutter_test · bloc_test · Mocktail · GitHub Actions · Play Console',
      '57 test suites guard the release gates.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Stack', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'The tools behind ${project.title}, grouped by what they are for.',
          style: theme.textTheme.bodyMedium?.copyWith(color: p.mutedText),
        ),
        const SizedBox(height: 24),
        for (final group in _groups) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: p.surfaceBorder),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 180,
                    child: Text(
                      group.$1,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                        color: p.accentInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group.$2,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          group.$3,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ImpactPanel extends StatelessWidget {
  const _ImpactPanel({required this.project});

  final ProtoProject project;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Impact', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          'What the work added up to.',
          style: theme.textTheme.bodyMedium?.copyWith(color: p.mutedText),
        ),
        const SizedBox(height: 26),
        StatGrid(stats: project.stats),
        const SizedBox(height: 30),
        FactsRow(facts: project.facts),
        const SizedBox(height: 30),
        const SectionLabel(text: 'Related work'),
        const SizedBox(height: 18),
        RelatedWork(projects: featured, current: project),
        const SizedBox(height: 24),
        PrevNextRow(
          previous: featured[featured.length - 1],
          next: featured[1],
        ),
      ],
    );
  }
}
