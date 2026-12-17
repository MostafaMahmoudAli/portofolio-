import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/project.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';
import 'type_tile.dart';

/// The "Related work" cards: the other featured projects, as small links.
///
/// They keep their own cover, or the designed fallback tile when the
/// sibling has no media on disk.
class ProjectRelatedWork extends StatelessWidget {
  const ProjectRelatedWork({super.key, required this.projects});

  final List<Project> projects;

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final phone = ScreenSize.of(context) == ScreenSize.phone;

    Widget card(Project project) => Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.surfaceBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push('/projects/${project.slug}'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: project.cover == null
                        ? TypeTile(title: project.title.of(locale))
                        : Image.network(
                            Uri.base.resolve(project.cover!).toString(),
                            fit: BoxFit.cover,
                            cacheWidth: (
                              400 * MediaQuery.devicePixelRatioOf(context)
                            ).round(),
                            errorBuilder: (context, error, stackTrace) =>
                                TypeTile(title: project.title.of(locale)),
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  project.title.of(locale),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    color: palette.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  project.subtitle.of(locale),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: palette.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (phone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, project) in projects.indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            card(project),
          ],
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, project) in projects.indexed) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(child: card(project)),
          ],
        ],
      ),
    );
  }
}
