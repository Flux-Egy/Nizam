import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nizam/core/backup/export_service.dart';

import '../support/test_database.dart';

void main() {
  test('CSV quotes commas, quotes and line breaks and hides sync columns', () {
    final csv = ExportService.toCsv([
      {
        'id': 'a',
        'title': 'Buy milk, eggs',
        'note': 'say "hi"\nnow',
        'is_dirty': 1,
      },
      {'id': 'b', 'title': 'يوم حلو', 'note': null, 'is_dirty': 1},
    ]);
    expect(csv.startsWith('\uFEFF'), isTrue);
    final lines = csv.substring(1).split('\r\n');
    expect(lines.first, 'id,title,note');
    expect(csv, contains('"Buy milk, eggs"'));
    expect(csv, contains('"say ""hi""\nnow"'));
    expect(csv, contains('b,يوم حلو,'));
    expect(csv, isNot(contains('is_dirty')));
  });

  test('empty data gives an empty CSV', () {
    expect(ExportService.toCsv(const []), '');
  });

  test('the PDF report is a real PDF with Arabic text', () async {
    final font = File('assets/fonts/IBMPlexSansArabic-Regular.ttf')
        .readAsBytesSync();
    final bytes = await ExportService.buildPdf(
      title: 'نظام: آخر 30 يوم',
      subtitle: '1 - 30',
      rows: const [('صلوات', '120'), ('Tasks', '14')],
      font: ByteData.sublistView(Uint8List.fromList(font)),
      rtl: true,
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });

  test('a fresh database exports nothing', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    expect(await ExportService(db).csvFiles(), isEmpty);
  });
}
