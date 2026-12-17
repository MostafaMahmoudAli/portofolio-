import 'package:flutter/material.dart';

import 'phone_frame.dart';
import 'project_poster.dart';
import 'type_tile.dart';

/// A portrait app capture shown as a device on a lit plate: the capture in a
/// slim bezel with one wide, soft shadow.
///
/// Every cover in the data is a portrait phone capture, so the frame is
/// portrait too — cropping it into a landscape box would turn it to mush.
/// A project with no media on disk falls back to the designed [TypeTile]
/// rather than a broken image.
class DeviceCapture extends StatelessWidget {
  const DeviceCapture({
    super.key,
    required this.src,
    required this.title,
    this.width = 230,
    this.hero = false,
    this.heroTag,
    this.onTap,
    this.semanticLabel,
    this.semanticButton = false,
  });

  /// The capture path relative to the web root, or null when the project has
  /// no media at all.
  final String? src;

  /// The project's title in the active language; it labels the fallback tile.
  final String title;

  /// The device's outer width, bezel included.
  final double width;

  /// Whether this device may fly to the project page as a Hero.
  final bool hero;

  /// The shared Hero tag; the landing plate and the detail stage use the same
  /// one so the capture flies between them.
  final String? heroTag;

  /// Makes the whole device a tap target.
  final VoidCallback? onTap;

  /// The label a screen reader announces for the device.
  final String? semanticLabel;

  /// Whether the device behaves as a button for assistive technology.
  final bool semanticButton;

  @override
  Widget build(BuildContext context) {
    final ratio = MediaQuery.devicePixelRatioOf(context);

    final capture = AspectRatio(
      aspectRatio: 0.5,
      child: src == null
          ? TypeTile(title: title)
          : Image.network(
              Uri.base.resolve(src!).toString(),
              fit: BoxFit.cover,
              cacheWidth: (width * ratio).round(),
              frameBuilder: (context, child, frame, synchronous) =>
                  frame != null ? child : TypeTile(title: title),
              errorBuilder: (context, error, stackTrace) =>
                  TypeTile(title: title),
            ),
    );

    final device = PhoneFrame(staged: true, width: width, child: capture);

    final flightShuttle = ProjectPoster(path: src);
    final heroDevice =
        hero && heroTag != null && !MediaQuery.disableAnimationsOf(context)
        ? Hero(
            tag: heroTag!,
            flightShuttleBuilder:
                (context, animation, direction, from, to) => flightShuttle,
            child: device,
          )
        : device;

    if (onTap == null && semanticLabel == null) {
      return RepaintBoundary(child: heroDevice);
    }

    return RepaintBoundary(
      child: Semantics(
        button: semanticButton,
        label: semanticLabel,
        image: semanticLabel != null && !semanticButton ? true : null,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: heroDevice,
        ),
      ),
    );
  }
}
