import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../database/app_database.dart';

/// Turns the user's data into files other apps can open: one CSV per table,
/// and a short PDF report.
class ExportService {
  ExportService(this._db);

  final AppDatabase _db;

  /// Sync bookkeeping that means nothing outside the app.
  static const Set<String> _hiddenColumns = {'is_dirty', 'deleted_at'};

  /// One CSV per table that has data, keyed by file name (`tasks.csv`).
  Future<Map<String, String>> csvFiles() async {
    final files = <String, String>{};
    for (final table in _db.allTables) {
      final name = table.actualTableName;
      final rows = await _db.customSelect('SELECT * FROM "$name"').get();
      final live = [
        for (final row in rows)
          if (row.data['deleted_at'] == null) row.data,
      ];
      if (live.isEmpty) continue;
      files['$name.csv'] = toCsv(live);
    }
    return files;
  }

  /// RFC 4180 CSV with a header row. Values with a comma, quote or line
  /// break are quoted. A UTF-8 byte order mark up front makes Excel read
  /// Arabic correctly.
  static String toCsv(List<Map<String, Object?>> rows) {
    if (rows.isEmpty) return '';
    final columns = [
      for (final key in rows.first.keys)
        if (!_hiddenColumns.contains(key)) key,
    ];
    String cell(Object? value) {
      final text = value?.toString() ?? '';
      if (text.contains(RegExp(r'[",\r\n]'))) {
        return '"${text.replaceAll('"', '""')}"';
      }
      return text;
    }

    final lines = [
      columns.map(cell).join(','),
      for (final row in rows) columns.map((c) => cell(row[c])).join(','),
    ];
    return '\uFEFF${lines.join('\r\n')}\r\n';
  }

  /// A one-page PDF: a title, a subtitle and rows of label and value.
  /// [font] must cover the language used (Arabic needs an Arabic font).
  static Future<Uint8List> buildPdf({
    required String title,
    required String subtitle,
    required List<(String, String)> rows,
    required ByteData font,
    required bool rtl,
  }) async {
    final ttf = pw.Font.ttf(font);
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        theme: pw.ThemeData.withFont(base: ttf, bold: ttf),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(title, style: const pw.TextStyle(fontSize: 26)),
            pw.SizedBox(height: 4),
            pw.Text(subtitle, style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 24),
            for (final (label, value) in rows)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 8),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(width: 0.5)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(label, style: const pw.TextStyle(fontSize: 14)),
                    pw.Text(value, style: const pw.TextStyle(fontSize: 14)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    return doc.save();
  }
}
