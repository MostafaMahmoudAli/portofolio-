import 'package:flutter/material.dart';

import 'data.dart';
import 'detail_widgets.dart';
import 'theme.dart';
import 'widgets.dart';

/// VARIANT I — The Editorial Case Study.
///
/// The detail page as a long-form argument: a hero with the facts, the work
/// told as a numbered narrative, alternating evidence bands, the walkthrough,
/// the screens, and finally somewhere to go next.
///
/// Layout: one column, full width, sections stacked. The page reads top to
/// bottom the way a case study reads.
///
/// Mood: magazine. Near-white, hairline rules, oversized numerals, air.
/// The screenshots carry the only colour.
class VariantI extends StatefulWidget {
  const VariantI({super.key, required this.pageScroll});

  final ScrollController pageScroll;

  @override
  State<VariantI> createState() => _VariantIState();
}

class _VariantIState extends State<VariantI> {
  static final _project = featured[0];

  final _keys = List.generate(6, (_) => GlobalKey());
  final _progress = List<double>.filled(6, 0);

  @override
  void initState() {
    super.initState();
    widget.pageScroll.addListener(_onScroll);
    scheduleInitialProgress(_onScroll);
  }

  @override
  void didUpdateWidget(covariant VariantI oldWidget) {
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
    final theme = Theme.of(context);
    final size = sizeOf(context);
    final isPhone = size == ProtoSize.phone;
    final project = _project;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DetailTopBar(index: 0, total: featured.length),
        const SizedBox(height: 40),

        // ── Hero ──────────────────────────────────────────────────────────
        Text(
          'CASE STUDY',
          style: theme.textTheme.labelSmall?.copyWith(
            color: p.accentInk,
            letterSpacing: 2.2,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          project.title,
          style: theme.textTheme.displayLarge?.copyWith(
            fontSize: isPhone ? 40 : 62,
            height: 1.05,
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            project.subtitle,
            style: theme.textTheme.titleMedium?.copyWith(
              color: p.mutedText,
              fontSize: 18,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 32),
        FactsRow(facts: project.facts),
        const SizedBox(height: 44),

        // The hero device, on a washed panel.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: p.isDark
                  ? [
                      p.accent.withValues(alpha: 0.12),
                      const Color(0xFF141817),
                    ]
                  : [
                      p.accent.withValues(alpha: 0.16),
                      const Color(0xFFEFF1EC),
                    ],
            ),
          ),
          child: Center(
            child: StagedShot(project: project, width: isPhone ? 210 : 268),
          ),
        ),
        const SizedBox(height: 56),

        // ── The work, as a numbered narrative ─────────────────────────────
        const SectionLabel(text: 'The work'),
        const SizedBox(height: 24),
        _Reveal(
          progress: _progress[0],
          child: NarrativeList(bullets: project.bullets),
        ),
        const SizedBox(height: 56),

        // ── Evidence bands: alternate the device and the text ────────────
        for (var i = 0; i < project.screens.length; i++) ...[
          if (i > 0) const SizedBox(height: 48),
          _Reveal(
            progress: _progress[1],
            child: _Band(
              image: project.screens[i],
              caption: 'Screen ${(i + 1).toString().padLeft(2, '0')} — '
                  'in-app capture',
              flip: i.isOdd,
              phone: isPhone,
            ),
          ),
        ],
        const SizedBox(height: 56),

        // ── Walkthrough ───────────────────────────────────────────────────
        const SectionLabel(text: 'Walkthrough'),
        const SizedBox(height: 20),
        _Reveal(
          progress: _progress[2],
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: PlayerPanel(
              project: project,
              caption: project.videoCaption,
            ),
          ),
        ),
        const SizedBox(height: 56),

        // ── Screens ───────────────────────────────────────────────────────
        const SectionLabel(text: 'Screens'),
        const SizedBox(height: 20),
        _Reveal(
          progress: _progress[3],
          child: ScreensReel(screens: project.screens),
        ),
        const SizedBox(height: 56),

        // ── Related work ──────────────────────────────────────────────────
        const SectionLabel(text: 'Related work'),
        const SizedBox(height: 20),
        _Reveal(
          progress: _progress[4],
          child: RelatedWork(projects: featured, current: project),
        ),
        const SizedBox(height: 36),
        PrevNextRow(
          previous: featured[featured.length - 1],
          next: featured[1],
        ),
        const SizedBox(height: 40),
        Text(
          'Variant I · The Editorial Case Study — one column, read top to bottom',
          style: theme.textTheme.labelSmall?.copyWith(
            color: p.accentInk.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// A band that fades and rises into place as it crosses the viewport.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final settle = captureMode
        ? 1.0
        : Curves.easeOutCubic.transform(
            ((progress - 0.12) / 0.42).clamp(0.0, 1.0),
          );
    return Opacity(
      opacity: (0.15 + settle * 0.85).clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(0, (1 - settle) * 26),
        child: child,
      ),
    );
  }
}

/// An evidence band: the capture on one side, the caption on the other.
class _Band extends StatelessWidget {
  const _Band({
    required this.image,
    required this.caption,
    required this.flip,
    required this.phone,
  });

  final String image;
  final String caption;
  final bool flip;
  final bool phone;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);

    final shot = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 9 / 19,
        child: Image.network(
          Uri.base.resolve(image).toString(),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => const TypeTileFallback(),
        ),
      ),
    );

    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 34, height: 1, color: p.accentInk),
        const SizedBox(height: 16),
        Text(
          caption,
          style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
        ),
        const SizedBox(height: 10),
        Text(
          'Captured from the shipped app — real screens, not marketing '
              'renders.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: p.mutedText,
            fontSize: 15,
          ),
        ),
      ],
    );

    if (phone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          shot,
          const SizedBox(height: 20),
          label,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (flip) Expanded(child: label) else SizedBox(width: 220, child: shot),
        const SizedBox(width: 40),
        if (flip) SizedBox(width: 220, child: shot) else Expanded(child: label),
      ],
    );
  }
}
