import 'package:flutter/material.dart';

import 'project_placeholder.dart';

/// Static media only: safe to use in a Hero shuttle, never owns a controller.
class ProjectPoster extends StatelessWidget {
  const ProjectPoster({super.key, required this.path, this.accent});

  final String? path;

  /// The project's own tint, used by the fallback placeholder.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    if (path == null) return ProjectPlaceholder(accent: accent);
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => Image.network(
        Uri.base.resolve(path!).toString(),
        fit: BoxFit.cover,
        // Decode at the size the poster is drawn at, not at the file's own
        // resolution: a full-resolution decode of every cover is wasted work.
        cacheWidth: constraints.maxWidth.isFinite
            ? (constraints.maxWidth * ratio).round()
            : null,
        frameBuilder: (context, child, frame, synchronous) =>
            frame != null ? child : ProjectPlaceholder(accent: accent),
        errorBuilder: (context, error, stackTrace) =>
            ProjectPlaceholder(accent: accent),
      ),
    );
  }
}
