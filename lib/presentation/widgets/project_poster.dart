import 'package:flutter/material.dart';

import 'project_placeholder.dart';

/// Static media only: safe to use in a Hero shuttle, never owns a controller.
class ProjectPoster extends StatelessWidget {
  const ProjectPoster({
    super.key,
    required this.path,
    this.accent,
    this.fallback,
  });

  final String? path;

  /// The project's own tint, used by the fallback placeholder.
  final Color? accent;

  /// A designed stand-in for a missing or not-yet-loaded poster.
  ///
  /// The neutral [ProjectPlaceholder] is used when this is null, so every
  /// other caller keeps the placeholder it had before.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final Widget standIn =
        fallback ?? ProjectPlaceholder(accent: accent);
    return path == null
        ? standIn
        : Image.network(
            Uri.base.resolve(path!).toString(),
            fit: BoxFit.cover,
            frameBuilder: (context, child, frame, synchronous) =>
                frame != null ? child : standIn,
            errorBuilder: (context, error, stackTrace) => standIn,
          );
  }
}
