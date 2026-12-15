/// Updates the address bar without reloading the page, so a captured variant
/// can be linked to directly.
///
/// The `web` package only compiles for the web, so the real implementation
/// lives behind a conditional import. On the VM (widget tests) this is a
/// no-op instead of a compile error.
library;

export 'url_sync_stub.dart' if (dart.library.js_interop) 'url_sync_web.dart';
