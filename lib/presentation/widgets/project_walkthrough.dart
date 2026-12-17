import 'package:flutter/material.dart';

import '../../core/models/project.dart';
import '../../core/models/project_video.dart';
import '../../core/models/project_videos.dart';
import '../../core/theme/app_colors.dart';
import 'project_video_player.dart';
import 'settled_route.dart';
import 'video_platform_picker.dart';

/// The walkthrough block: the project's own recording, inline in the story.
///
/// The recording is a portrait capture, so it is letterboxed on a dark field
/// inside a 16:10 panel rather than cropped to fill it. A `web` recording is
/// landscape and fills the same panel.
class ProjectWalkthrough extends StatefulWidget {
  const ProjectWalkthrough({
    super.key,
    required this.project,
    this.platform,
    this.onPlatformChanged,
  });

  final Project project;

  /// The platform the page is showing. Null means the primary recording.
  final VideoPlatform? platform;

  /// Called when the reader picks another platform. The page keeps the
  /// choice, so it survives a layout change.
  final ValueChanged<VideoPlatform>? onPlatformChanged;

  @override
  State<ProjectWalkthrough> createState() => _ProjectWalkthroughState();
}

class _ProjectWalkthroughState extends State<ProjectWalkthrough> {
  VideoPlatform? _local;

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final available = project.videos.available;

    // The page may be opened on a platform, but only a recorded one counts.
    final initial = available.any((entry) => entry.$1 == widget.platform)
        ? widget.platform
        : null;
    final selected = _local ?? initial;
    final entry = available
        .where((entry) => entry.$1 == selected)
        .firstOrNull;
    final video = entry?.$2 ?? project.videos.primary?.$2;

    final additional = <ProjectVideo>[];
    for (final videos in project.additionalVideos) {
      for (final entry in videos.available) {
        additional.add(entry.$2);
      }
      // `web` is not part of `available`: handle it explicitly, or a web
      // recording renders nothing at all.
      final web = videos.web;
      if (web != null) additional.add(web);
    }

    if (video == null && additional.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (available.length > 1)
          VideoPlatformPicker(
            selected: entry?.$1 ?? available.first.$1,
            onChanged: (value) {
              setState(() => _local = value);
              widget.onPlatformChanged?.call(value);
            },
          ),
        if (available.length > 1) const SizedBox(height: 18),
        if (video != null)
          _WalkthroughPanel(
            key: ValueKey('walkthrough-${video.src}'),
            video: video,
            title: project.title.of(Localizations.localeOf(context)),
          ),
        for (final extra in additional) ...[
          const SizedBox(height: 24),
          _WalkthroughPanel(
            key: ValueKey('walkthrough-${extra.src}'),
            video: extra,
            title: project.title.of(Localizations.localeOf(context)),
          ),
        ],
      ],
    );
  }
}

/// One recording: a graphite chrome around a 16:10 panel, with the caption
/// underneath.
class _WalkthroughPanel extends StatelessWidget {
  const _WalkthroughPanel({
    super.key,
    required this.video,
    required this.title,
  });

  final ProjectVideo video;

  /// The project's title: it labels the player's placeholder and error card.
  final String title;

  /// The player chrome. These two graphite tones are surfaces, not palette
  /// tokens: the panel stays dark in both themes so a portrait capture reads
  /// as a screen.
  static const _chrome = Color(0xFF23272A);
  static const _field = Color(0xFF141918);

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: _chrome,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(10),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SettledRoute(
                builder: (context) => ProjectVideoPlayer(
                  video: video,
                  // The player's title labels its placeholder and error card:
                  // it is the project, not the recording.
                  title: title,
                  fieldColor: _field,
                ),
              ),
            ),
          ),
        ),
        if (video.caption case final caption?) ...[
          const SizedBox(height: 10),
          Text(
            caption.of(locale),
            style: theme.textTheme.labelSmall?.copyWith(
              color: palette.mutedText,
            ),
          ),
        ],
      ],
    );
  }
}
