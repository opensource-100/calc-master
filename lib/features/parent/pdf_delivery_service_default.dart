import 'dart:io';

import 'pdf_delivery_service.dart';

class PlatformPdfDeliveryService implements PdfDeliveryService {
  @override
  Future<PdfDeliveryResult> deliver({
    required List<int> bytes,
    required String fileName,
  }) async {
    final directory = Directory.systemTemp;
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return PdfDeliveryResult.saved(file.path);
  }
}
