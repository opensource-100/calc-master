// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'pdf_delivery_service.dart';

class PlatformPdfDeliveryService implements PdfDeliveryService {
  @override
  Future<PdfDeliveryResult> deliver({
    required List<int> bytes,
    required String fileName,
  }) async {
    final blob = html.Blob(<dynamic>[bytes], 'application/pdf');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..download = fileName
      ..style.display = 'none';

    html.document.body?.children.add(anchor);
    anchor.click();
    anchor.remove();
    html.Url.revokeObjectUrl(url);

    return PdfDeliveryResult.downloadStarted(fileName);
  }
}
