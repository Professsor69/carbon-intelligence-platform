import 'dart:js_interop';
import 'package:web/web.dart' as web;

void downloadFileWeb({
  required String fileName,
  required String content,
  String mimeType = 'text/html',
}) {
  final blobParts = [content.toJS].toJS;
  final blob = web.Blob(blobParts, web.BlobPropertyBag(type: mimeType));
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor.href = url;
  anchor.download = fileName;
  anchor.style.display = 'none';
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}

void printOrSavePdfWeb({
  required String htmlContent,
  required String title,
}) {
  final win = web.window.open('', '_blank');
  if (win != null) {
    win.document.open();
    win.document.write(htmlContent.toJS);
    win.document.close();
    web.window.setTimeout(
      ((JSAny? _) {
        win.focus();
        win.print();
      }).toJS,
      400.toJS,
    );
  }
}
