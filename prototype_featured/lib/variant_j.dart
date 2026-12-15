import 'package:flutter/material.dart';

import 'data.dart';
import 'detail_widgets.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT J — The Studio Split.
///
/// The detail page as a workspace: the app itself stays pinned on the left
/// while the story scrolls on the right, and a rail of screenshots under the
/// device lets you change what the device is showing.
///
/// Layout: a fixed 360px stage column beside a fluid narrative column.
/// The stage holds the device; the rail beneath it swaps the device's image.
///
/// Mood: calm and engineered. Bright, mint accents, high information density
/// with a clear hierarchy — the "senior engineer" read.
class VariantJ extends StatefulWidget {
  const VariantJ({super.key});

  @override
  State<VariantJ> createState() => _VariantJState();
}

class _VariantJState extends State<VariantJ>
    with SingleTickerProviderStateMixin {
  static final _project = featured[0];

  /// Which frame the stage is showing: 0 is the cover, the rest are screens.
  int _frame = 0;

  bool _notesOpen = false;

  /// The halo under the device breathes, so the stage feels alive.
  late final AnimationController _breathe = AnimationController(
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
    if (!MediaQuery.disableAnimationsOf(context) && !_breathe.isAnimating) {
      _breathe.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breathe.dispose();
    super.dispose();
  }

  List<String> get _frames => [
    if (_project.cover != null) _project.cover!,
    ..._project.screens,
  ];

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final size = sizeOf(context);
    final isPhone = size == ProtoSize.phone;
    final project = _project;

    final stage = _Stage(
      project: project,
      frame: _frames[_frame],
      breathe: MediaQuery.disableAnimationsOf(context) ? null : _breathe,
    );

    final rail = _Rail(
      frames: _frames,
      selected: _frame,
      onSelect: (index) => setState(() => _frame = index),
    );

    final narrative = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          project.title,
          style: theme.textTheme.headlineLarge?.copyWith(fontSize: 36),
        ),
        const SizedBox(height: 10),
        Text(
          project.subtitle,
          style: theme.textTheme.titleMedium?.copyWith(
            color: p.mutedText,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final tech in project.tech) TechChip(label: tech),
          ],
        ),
        const SizedBox(height: 24),

        // At a glance.
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.surfaceBorder),
            color: p.isDark
                ? const Color(0x14FFFFFF)
                : Colors.white.withValues(alpha: 0.6),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel(text: 'At a glance'),
                const SizedBox(height: 16),
                Text(
                  project.summary,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 18),
                StatGrid(stats: project.stats),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),

        // What I owned.
        const SectionLabel(text: 'What I owned'),
        const SizedBox(height: 18),
        NarrativeList(bullets: project.bullets, size: 16),
        const SizedBox(height: 32),

        // Technical notes: an accordion, so the page can go deep without
        // burying the story.
        _Notes(
          open: _notesOpen,
          onToggle: () => setState(() => _notesOpen = !_notesOpen),
        ),
        const SizedBox(height: 32),

        // The walkthrough, inline.
        const SectionLabel(text: 'Walkthrough'),
        const SizedBox(height: 18),
        PlayerPanel(project: project, caption: project.videoCaption),
        const SizedBox(height: 32),

        // Facts.
        FactsRow(facts: project.facts),
        const SizedBox(height: 32),

        RelatedWork(projects: featured, current: project),
        const SizedBox(height: 24),
        PrevNextRow(
          previous: featured[featured.length - 1],
          next: featured[1],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DetailTopBar(index: 0, total: featured.length),
        const SizedBox(height: 28),
        if (isPhone)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: stage),
              const SizedBox(height: 20),
              rail,
              const SizedBox(height: 28),
              narrative,
            ],
          )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 360, child: Column(children: [stage, rail])),
                const SizedBox(width: 48),
                Expanded(child: narrative),
              ],
            ),
          ),
        const SizedBox(height: 36),
        Text(
          'Variant J · The Studio Split — the app stays pinned while the '
          'story scrolls',
          style: theme.textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// The pinned device stage: the capture on a breathing mint halo.
class _Stage extends StatelessWidget {
  const _Stage({
    required this.project,
    required this.frame,
    this.breathe,
  });

  final ProtoProject project;
  final String frame;
  final Animation<double>? breathe;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);

    final image = Image.network(
      Uri.base.resolve(frame).toString(),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => const TypeTileFallback(),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const TypeTileFallback(),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 34),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: p.isDark ? const Color(0xFF141817) : const Color(0xFFEDEFE9),
      ),
      child: Center(
        child: AnimatedBuilder(
          animation: breathe ?? const AlwaysStoppedAnimation(1),
          builder: (context, child) {
            final t = breathe == null ? 1.0 : breathe!.value;
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    p.accent.withValues(alpha: 0.20 + t * 0.10),
                    p.accent.withValues(alpha: 0.0),
                  ],
                ),
              ),
              child: child,
            );
          },
          child: Container(
            width: 244,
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
          ),
        ),
      ),
    );
  }
}

/// The rail under the stage: every frame of the project, tap to swap.
class _Rail extends StatelessWidget {
  const _Rail({
    required this.frames,
    required this.selected,
    required this.onSelect,
  });

  final List<String> frames;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        children: [
          for (var i = 0; i < frames.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            GestureDetector(
              onTap: () => onSelect(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: i == selected ? p.accentInk : p.surfaceBorder,
                    width: i == selected ? 1.6 : 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.network(
                    Uri.base.resolve(frames[i]).toString(),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.accent.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The technical-notes accordion.
class _Notes extends StatefulWidget {
  const _Notes({required this.open, required this.onToggle});

  final bool open;
  final VoidCallback onToggle;

  @override
  State<_Notes> createState() => _NotesState();
}

class _NotesState extends State<_Notes> {
  static const _items = [
    (
      'Architecture',
      'Feature-first Clean Architecture across 23 modules, wired with get_it '
          'and go_router.',
    ),
    (
      'Real-time',
      'A custom SSE client over Dio with stream cancellation, an idle '
          'watchdog and last-event-id resumption.',
    ),
    (
      'Security',
      'OCR national-ID verification, root and jailbreak gating, biometric '
          'sign-in, Firebase App Check and QR device linking.',
    ),
    (
      'Delivery',
      'Three build flavors, 57 test suites, signed releases promoted through '
          'GitHub Actions release gates.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.surfaceBorder),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: widget.onToggle,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Technical notes',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: widget.open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 240),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: p.accentInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: widget.open
                ? Column(
                    children: [
                      for (final item in _items)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.$1,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontSize: 14,
                                  color: p.accentInk,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.$2,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontSize: 14,
                                  color: p.mutedText,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
