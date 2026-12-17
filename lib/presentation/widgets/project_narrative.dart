import 'package:flutter/material.dart';

import '../../core/models/localized_text.dart';
import '../../core/theme/app_colors.dart';
import 'marked_text.dart';

/// "What I owned": the project's bullets as a numbered narrative.
///
/// A number in the margin reads as ownership rather than a checklist. The
/// bullet text goes through [MarkedText], so `**bold**` markers in the data
/// render as emphasis instead of printing literally.
class ProjectNarrative extends StatelessWidget {
  const ProjectNarrative({super.key, required this.bullets});

  final List<LocalizedText> bullets;

  @override
  Widget build(BuildContext context) {
    if (bullets.isEmpty) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, bullet) in bullets.indexed) ...[
          if (i > 0) const SizedBox(height: 26),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 48,
                child: Text(
                  (i + 1).toString().padLeft(2, '0'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 20,
                    color: palette.accentInk,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MarkedText(
                  bullet.of(locale),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 16,
                    height: 1.55,
                    color: palette.text,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
