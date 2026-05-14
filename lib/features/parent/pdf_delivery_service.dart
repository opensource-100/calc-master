import 'pdf_delivery_service_default.dart'
    if (dart.library.html) 'pdf_delivery_service_web.dart';

abstract class PdfDeliveryService {
  factory PdfDeliveryService() = PlatformPdfDeliveryService;

  Future<PdfDeliveryResult> deliver({
    required List<int> bytes,
    required String fileName,
  });
}

class PdfDeliveryResult {
  const PdfDeliveryResult._({
    required this.message,
    this.savedPath,
  });

  const PdfDeliveryResult.saved(String path)
    : this._(
        message: '已导出 PDF：$path',
        savedPath: path,
      );

  const PdfDeliveryResult.downloadStarted(String fileName)
    : this._(
        message: '浏览器已开始下载 $fileName',
      );

  final String message;
  final String? savedPath;
}
