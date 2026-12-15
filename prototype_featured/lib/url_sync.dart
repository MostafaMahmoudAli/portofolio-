/// Keeps the prototype's URL in sync with the selected variant.
///
/// The prototype runs in a browser, but its widget tests run on the Dart VM,
/// where `package:web` cannot be compiled. The conditional export below picks
/// the no-op on the VM and the real DOM call in a browser.
library;

export 'url_sync_stub.dart' if (dart.library.js_interop) 'url_sync_web.dart';
