import 'package:flutter/foundation.dart';

import 'seekable_video_stub.dart'
    if (dart.library.js_interop) 'seekable_video_web.dart'
    as platform;

/// `flutter run`'s server ignores Range requests, so the browser
/// cannot seek. Outside release, play an in-memory copy instead.
Future<Uri> seekableVideoUri(Uri uri) async =>
    kReleaseMode ? uri : platform.loadVideo(uri);
