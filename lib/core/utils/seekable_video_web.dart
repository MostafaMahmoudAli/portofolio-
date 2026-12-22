import 'dart:js_interop';

import 'package:web/web.dart' as web;

// shortcut: copies stay in memory until reload, revoke them if this ever ships.
final _copies = <Uri, Future<Uri>>{};

Future<Uri> loadVideo(Uri uri) => _copies[uri] ??= _copy(uri);

Future<Uri> _copy(Uri uri) async {
  try {
    final response = await web.window.fetch(uri.toString().toJS).toDart;
    if (!response.ok) return uri;
    final blob = await response.blob().toDart;
    return Uri.parse(web.URL.createObjectURL(blob));
  } catch (_) {
    // The player reports the failure when it loads the original address.
    return uri;
  }
}
