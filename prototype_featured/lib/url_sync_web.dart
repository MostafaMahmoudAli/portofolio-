import 'package:web/web.dart' as web;

/// The web implementation: rewrite the query string in place.
void syncUrlQuery(Map<String, String> query) {
  final url = Uri.base.replace(queryParameters: query);
  web.window.history.replaceState(null, '', url.toString());
}
