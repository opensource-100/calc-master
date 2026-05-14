import 'package:calc_master/features/parent/worksheet_generator.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfExportService {
  PdfExportService({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const _fontAssetPath = 'assets/fonts/HarmonyOS_SansSC_Regular.ttf';
  static const _boldFontAssetPath = 'assets/fonts/HarmonyOS_SansSC_Semibold.ttf';
  static const int _firstPageQuestions = 27;
  static const int _followUpPageQuestions = 24;
  static const int _questionColumns = 3;

  final AssetBundle _bundle;
  Future<pw.Font>? _fontLoader;
  Future<pw.Font>? _boldFontLoader;

  Future<Uint8List> buildWorksheetPdf(Worksheet sheet) async {
    final baseFont = await _loadBaseFont();
    final boldFont = await _loadBoldFont();
    final document = pw.Document();
    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final pages = paginateQuestions(sheet.questions);

    for (var pageIndex = 0; pageIndex < pages.length; pageIndex++) {
      final pageQuestions = pages[pageIndex];
      final startNumber = startNumberForPage(pages, pageIndex);
      document.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          theme: pw.ThemeData.withFont(base: baseFont, bold: boldFont),
          margin: const pw.EdgeInsets.fromLTRB(24, 24, 24, 24),
          build: (context) {
            if (shouldShowHeaderCard(pageIndex)) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(
                    title: headerTitleForPage(sheet.title, pageIndex),
                    dateStr: dateStr,
                    pageIndex: pageIndex,
                    pageCount: pages.length,
                  ),
                  pw.SizedBox(height: 14),
                  _buildMetaRow(
                    totalQuestions: sheet.questions.length,
                    pageQuestions: pageQuestions.length,
                  ),
                  pw.SizedBox(height: 16),
                  pw.Expanded(
                    child: _buildQuestionGrid(pageQuestions, startNumber),
                  ),
                  pw.SizedBox(height: 12),
                  _buildFooter(pageIndex + 1, pages.length),
                ],
              );
            }

            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Expanded(
                  child: _buildQuestionGrid(pageQuestions, startNumber),
                ),
              ],
            );
          },
        ),
      );
    }

    return document.save();
  }

  String headerTitleForPage(String title, int pageIndex) {
    return pageIndex == 0 ? title : '';
  }

  bool shouldShowHeaderCard(int pageIndex) {
    return pageIndex == 0;
  }

  int startNumberForPage(
    List<List<WorksheetQuestion>> pages,
    int pageIndex,
  ) {
    var total = 1;
    for (var i = 0; i < pageIndex; i += 1) {
      total += pages[i].length;
    }
    return total;
  }

  List<List<WorksheetQuestion>> paginateQuestions(
    List<WorksheetQuestion> questions,
  ) {
    if (questions.isEmpty) {
      return const [[]];
    }

    final pages = <List<WorksheetQuestion>>[];
    var offset = 0;
    var pageIndex = 0;
    while (offset < questions.length) {
      final pageSize =
          pageIndex == 0 ? _firstPageQuestions : _followUpPageQuestions;
      pages.add(
        questions.skip(offset).take(pageSize).toList(growable: false),
      );
      offset += pageSize;
      pageIndex += 1;
    }
    return pages;
  }

  pw.Widget _buildHeader({
    required String title,
    required String dateStr,
    required int pageIndex,
    required int pageCount,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '口算练习单',
                    style: pw.TextStyle(
                      fontSize: 10,
                      color: PdfColor.fromHex('#5B6B88'),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  if (title.isNotEmpty)
                    pw.Text(
                      title,
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex('#13233A'),
                      ),
                    ),
                ],
              ),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  '第 ${pageIndex + 1} / $pageCount 页',
                  style: pw.TextStyle(
                    fontSize: 11,
                    color: PdfColor.fromHex('#13233A'),
                  ),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  dateStr,
                  style: pw.TextStyle(
                    fontSize: 9,
                    color: PdfColor.fromHex('#6B7A90'),
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Container(height: 1, color: PdfColor.fromHex('#CBD5E1')),
      ],
    );
  }

  pw.Widget _buildMetaRow({
    required int totalQuestions,
    required int pageQuestions,
  }) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildMetaText('姓名：________________'),
        pw.SizedBox(width: 10),
        _buildMetaText('班级 / 日期：________________'),
        pw.SizedBox(width: 10),
        _buildMetaText('本页题量：$pageQuestions / 共 $totalQuestions 题'),
      ],
    );
  }

  pw.Widget _buildMetaText(String text) {
    return pw.Expanded(
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: pw.FontWeight.bold,
          color: PdfColor.fromHex('#1C2D44'),
        ),
      ),
    );
  }

  pw.Widget _buildQuestionGrid(
    List<WorksheetQuestion> questions,
    int startNumber,
  ) {
    final rows = <pw.TableRow>[];

    for (var i = 0; i < questions.length; i += _questionColumns) {
      final rowQuestions = questions.skip(i).take(_questionColumns).toList();
      final rowCells = <pw.Widget>[];
      for (var j = 0; j < _questionColumns; j++) {
        final question = j < rowQuestions.length ? rowQuestions[j] : null;
        rowCells.add(
          question == null
              ? pw.SizedBox()
              : _buildQuestionCard(
                  number: startNumber + i + j,
                  expression: question.expression,
                ),
        );
      }
      rows.add(pw.TableRow(children: rowCells));
    }

    return pw.Table(
      columnWidths: {
        for (var i = 0; i < _questionColumns; i += 1)
          i: const pw.FlexColumnWidth(),
      },
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.top,
      children: rows,
    );
  }

  pw.Widget _buildQuestionCard({
    required int number,
    required String expression,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(6, 4, 12, 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.start,
        children: [
          pw.Text(
            number.toString().padLeft(2, '0'),
            style: pw.TextStyle(
              fontSize: 10,
              color: PdfColor.fromHex('#6E7D92'),
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            '$expression =',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#13233A'),
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Container(
            height: 1,
            width: double.infinity,
            color: PdfColor.fromHex('#AABBD2'),
          ),
          pw.SizedBox(height: 18),
        ],
      ),
    );
  }

  pw.Widget _buildFooter(int pageNumber, int pageCount) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          '先做会做的，再回头处理难题。',
          style: pw.TextStyle(
            fontSize: 9,
            color: PdfColor.fromHex('#7A889B'),
          ),
        ),
        pw.Text(
          '家庭口算 · 第 $pageNumber/$pageCount 页',
          style: pw.TextStyle(
            fontSize: 9,
            color: PdfColor.fromHex('#7A889B'),
          ),
        ),
      ],
    );
  }

  Future<pw.Font> _loadBaseFont() {
    return _fontLoader ??= _bundle.load(_fontAssetPath).then(pw.Font.ttf);
  }

  Future<pw.Font> _loadBoldFont() {
    return _boldFontLoader ??=
        _bundle.load(_boldFontAssetPath).then(pw.Font.ttf);
  }
}
