import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The small rule-and-label eyebrow that opens a section.
///
/// It is deliberately quiet: a mint rule, then the section name in uppercase.
/// It replaces a full [SectionTitle] inside the narrative column, where a
/// headline would fight the project title above it.
class SectionEyebrow extends StatelessWidget {
  const SectionEyebrow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 28,
          child: Divider(color: palette.accentInk, thickness: 1),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            text.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: palette.accentInk,
              letterSpacing: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
