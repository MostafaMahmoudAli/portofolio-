import 'package:web/web.dart' as web;

/// The browser implementation: replace the current history entry so the
/// selected variant can be linked to directly.
void syncUrl(String url) {
  web.window.history.replaceState(null, '', url);
}
