import 'package:flutter/material.dart';

import '../../core/models/project.dart';
import '../../core/theme/app_colors.dart';
import 'project_placeholder.dart';
import 'project_poster.dart';
import 'project_video_player.dart';

/// A browser-style, landscape frame for projects without phone videos. It
/// plays the project's `web` video when one is set, else shows the cover.
class LandscapeProjectFrame extends StatelessWidget {
  const LandscapeProjectFrame({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final title = project.title.of(Localizations.localeOf(context));
    final video = project.videos.web;
    final route = ModalRoute.of(context);
    return Semantics(
      image: video == null,
      label: title,
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: palette.background,
            border: Border.all(
              color: project.accentColor.withValues(alpha: 0.5),
            ),
            borderRadius: BorderRadiusDirectional.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(8),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Icon(
                    Icons.desktop_windows_outlined,
                    size: 20,
                    color: palette.mutedText,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadiusDirectional.circular(8),
                    child: SizedBox.expand(
                      child: AnimatedBuilder(
                        animation: Listenable.merge([
                          route?.animation,
                          route?.secondaryAnimation,
                        ]),
                        builder: (context, _) {
                          final settled =
                              route == null ||
                              (route.isCurrent &&
                                  route.animation?.status ==
                                      AnimationStatus.completed &&
                                  route.secondaryAnimation?.status ==
                                      AnimationStatus.dismissed);
                          return video == null || !settled
                              ? ProjectPoster(
                                  path: video?.poster ?? project.cover,
                                  accent: project.accentColor,
                                )
                              : ProjectVideoPlayer(
                                  key: ValueKey(video.src),
                                  video: video,
                                  title: title,
                                  errorFallback: ProjectPlaceholder(
                                    title: title,
                                  ),
                                );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
