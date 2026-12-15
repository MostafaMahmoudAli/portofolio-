import 'package:flutter/material.dart';

import 'theme.dart';
import 'url_sync.dart';
import 'variant_a.dart';
import 'variant_b.dart';
import 'variant_c.dart';
import 'variant_d.dart';
import 'variant_e.dart';
import 'variant_f.dart';
import 'variant_g.dart';
import 'variant_h.dart';
import 'variant_i.dart';
import 'variant_j.dart';
import 'variant_k.dart';
import 'variant_l.dart';
import 'widgets.dart';

void main() {
  runApp(const ProtoApp());
}

class ProtoApp extends StatefulWidget {
  const ProtoApp({super.key});

  @override
  State<ProtoApp> createState() => _ProtoAppState();
}

class _ProtoAppState extends State<ProtoApp> {
  Brightness _brightness = Brightness.light;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Featured Projects — cinematic direction prototypes',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(_brightness),
      home: ProtoShell(
        brightness: _brightness,
        onToggleBrightness: () => setState(() {
          _brightness = _brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light;
        }),
      ),
    );
  }
}

/// The shell: a sticky switcher across the top, then the selected variant.
class ProtoShell extends StatefulWidget {
  const ProtoShell({
    super.key,
    required this.brightness,
    required this.onToggleBrightness,
  });

  final Brightness brightness;
  final VoidCallback onToggleBrightness;

  @override
  State<ProtoShell> createState() => _ProtoShellState();
}

class _ProtoShellState extends State<ProtoShell> {
  int _variant = 0;

  /// 0 = the landing section directions, 1 = the detail page directions.
  int _group = 0;

  /// One page scroll, shared with the scrollytelling variant.
  final _pageScroll = ScrollController();

  static const _landingLabels = [
    'A · Spotlight Bento',
    'B · Editorial Filmstrip',
    'C · Depth Stack',
    'D · Scrollytelling',
    'E · Depth Gallery',
    'F · Spotlight Showcase',
    'G · Film Strip',
    'H · Editorial Mosaic',
  ];

  static const _detailLabels = [
    'I · Editorial Case Study',
    'J · Studio Split',
    'K · Cinematic Showcase',
    'L · Segmented Deep Dive',
  ];

  List<String> get _labels =>
      _group == 0 ? _landingLabels : _detailLabels;

  @override
  void initState() {
    super.initState();
    // ?capture=1 opens every scroll-driven fade, so a still screenshot shows
    // the full design rather than only the scrolled-into-view part.
    captureMode = Uri.base.queryParameters['capture'] == '1';
    // ?v=0..7 picks a landing variant and ?v=8..11 a detail variant, so each
    // one can be captured directly by URL.
    final raw = Uri.base.queryParameters['v'];
    final parsed = int.tryParse(raw ?? '');
    if (parsed != null && parsed >= 0 && parsed < _landingLabels.length) {
      _variant = parsed;
    } else if (parsed != null &&
        parsed >= _landingLabels.length &&
        parsed < _landingLabels.length + _detailLabels.length) {
      _group = 1;
      _variant = parsed;
    }
  }

  @override
  void dispose() {
    _pageScroll.dispose();
    super.dispose();
  }

  void _select(int index) {
    final global = _group == 0 ? index : _landingLabels.length + index;
    setState(() => _variant = global);
    syncUrlQuery({'v': '$global'});
  }

  void _setGroup(int group) {
    setState(() {
      _group = group;
      _variant = group == 0 ? 0 : _landingLabels.length;
    });
    syncUrlQuery({'v': '$_variant'});
  }

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);

    return Scaffold(
      body: Stack(
        children: [
          // The stage: a soft key light and grain, shared by all variants.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: p.background),
            ),
          ),
          Positioned.fill(child: const KeyLight(opacity: 0.10)),
          const Positioned.fill(child: GrainOverlay()),

          Column(
            children: [
              _Switcher(
                title: _group == 0
                    ? 'Featured Projects · landing directions'
                    : 'Project detail · page directions',
                labels: _labels,
                selected: _group == 0 ? _variant : _variant - _landingLabels.length,
                group: _group,
                brightness: widget.brightness,
                onSelect: _select,
                onGroup: _setGroup,
                onToggleBrightness: widget.onToggleBrightness,
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _pageScroll,
                  padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 64),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: _variantBody(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _variantBody() => switch (_variant) {
    0 => const VariantA(),
    1 => VariantB(pageScroll: _pageScroll),
    2 => const VariantC(),
    3 => VariantD(pageScroll: _pageScroll),
    4 => VariantE(pageScroll: _pageScroll),
    5 => const VariantF(),
    6 => VariantG(pageScroll: _pageScroll),
    7 => VariantH(pageScroll: _pageScroll),
    8 => VariantI(pageScroll: _pageScroll),
    9 => const VariantJ(),
    10 => VariantK(pageScroll: _pageScroll),
    _ => const VariantL(),
  };
}

class _Switcher extends StatelessWidget {
  const _Switcher({
    required this.title,
    required this.labels,
    required this.selected,
    required this.group,
    required this.brightness,
    required this.onSelect,
    required this.onGroup,
    required this.onToggleBrightness,
  });

  final String title;
  final List<String> labels;
  final int selected;
  final int group;
  final Brightness brightness;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onGroup;
  final VoidCallback onToggleBrightness;

  @override
  Widget build(BuildContext context) {
    final p = Proto.of(context);
    final theme = Theme.of(context);
    final isPhone = sizeOf(context) == ProtoSize.phone;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(isPhone ? 12 : 24, 10, isPhone ? 12 : 24, 10),
      decoration: BoxDecoration(
        color: p.isDark ? const Color(0xE6101413) : const Color(0xE6FFFFFF),
        border: Border(bottom: BorderSide(color: p.surfaceBorder)),
      ),
      child: Row(
        children: [
          if (!isPhone) ...[
            // Flexible, so the title shrinks instead of overflowing the row on
            // a narrow desktop window.
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: p.mutedText),
              ),
            ),
            const SizedBox(width: 20),
          ],
          // Landing / Detail switch.
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: p.surfaceBorder),
            ),
            child: Row(
              children: [
                for (final entry in const [(0, 'Landing'), (1, 'Detail')])
                  GestureDetector(
                    onTap: () => onGroup(entry.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: group == entry.$1
                            ? p.accent.withValues(alpha: 0.16)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        entry.$2,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: group == entry.$1
                              ? p.accentInk
                              : p.mutedText,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < labels.length; i++) ...[
                    GestureDetector(
                      onTap: () => onSelect(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: i == selected
                              ? p.accent.withValues(alpha: 0.16)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: i == selected
                                ? p.accentInk
                                : p.surfaceBorder,
                          ),
                        ),
                        child: Text(
                          labels[i],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: i == selected ? p.accentInk : p.mutedText,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onToggleBrightness,
            child: Tooltip(
              message: 'Toggle light / dark',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: p.surfaceBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: Icon(
                    brightness == Brightness.light
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined,
                    size: 18,
                    color: p.text,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
