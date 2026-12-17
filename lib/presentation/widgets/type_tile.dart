import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// The designed fallback for a project with no media on disk: a soft mint
/// field with the project title set large and the initials ghosted behind it.
///
/// It exists so a missing file reads as an intentional tile instead of a
/// broken image. Everything is graphite + mint, never the project accent.
class TypeTile extends StatelessWidget {
  const TypeTile({super.key, required this.title});

  /// The project's title, already in the active language.
  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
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
          colors: [
            palette.accent.withValues(alpha: 0.26),
            palette.accent.withValues(alpha: 0.10),
            palette.background,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Stack(
          children: [
            PositionedDirectional(
              start: 0,
              bottom: -14,
              child: Text(
                initials,
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 96,
                  height: 1,
                  color: palette.accent.withValues(alpha: 0.34),
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.bottomStart,
              child: Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: palette.text,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
