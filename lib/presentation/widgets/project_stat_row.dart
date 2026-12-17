import 'package:flutter/material.dart';

import '../../core/models/localized_pair.dart';
import '../../core/theme/app_colors.dart';

/// The short numbers under the summary: a big value over an uppercase label.
///
/// The values come from the data file, so this widget only decides how they
/// are set.
class ProjectStatRow extends StatelessWidget {
  const ProjectStatRow({super.key, required this.stats});

  final List<LocalizedPair> stats;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);

    return Wrap(
      spacing: 28,
      runSpacing: 24,
      children: [
        for (final stat in stats)
          SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stat.value.of(locale),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 40,
                    height: 1,
                    color: palette.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  stat.label.of(locale).toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    color: palette.mutedText,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
