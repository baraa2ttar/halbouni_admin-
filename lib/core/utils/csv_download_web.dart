import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Triggers a browser download of [content] as a CSV file named [filename].
///
/// Uses `package:web` (with `dart:js_interop` for the typed-array bridge)
/// instead of the removed `dart:html`.
void downloadCsv(String content, String filename) {
  final blob = web.Blob(
    <JSUint8Array>[utf8.encode(content).toJS].toJS,
    web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);

  // The anchor has to be in the document for the click to be dispatched in
  // every browser, so attach it, click it, then detach and release the URL.
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body!.append(anchor.toJS);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}
