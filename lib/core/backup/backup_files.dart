import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Moves backup JSON in and out of the app: the Android share sheet, the
/// system "save as" dialog and the file picker.
abstract final class BackupFiles {
  /// e.g. `nizam-backup-2026-01-31-2145.json`.
  static String fileName(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'nizam-backup-${now.year}-${two(now.month)}-${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}.json';
  }

  /// Opens the share sheet so the backup can go to Drive, WhatsApp, email…
  static Future<void> share(String json, DateTime now) async {
    final directory = await getTemporaryDirectory();
    final file = File(p.join(directory.path, fileName(now)));
    await file.writeAsString(json);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: 'application/json')]),
    );
  }

  /// Shares several generated files at once (CSV, PDF).
  static Future<void> shareFiles(
    Map<String, List<int>> files,
    String mimeType,
  ) async {
    final directory = await getTemporaryDirectory();
    final shared = <XFile>[];
    for (final MapEntry(:key, :value) in files.entries) {
      final file = File(p.join(directory.path, key));
      await file.writeAsBytes(value);
      shared.add(XFile(file.path, mimeType: mimeType));
    }
    await SharePlus.instance.share(ShareParams(files: shared));
  }

  /// Lets the user choose where to save the backup on the device.
  /// Returns false if they cancelled.
  static Future<bool> saveToDevice(String json, DateTime now) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName(now),
      bytes: utf8.encode(json),
      mimeType: 'application/json',
    );
    return saved != null;
  }

  /// Lets the user pick a backup file. Returns its text, or null if they
  /// cancelled.
  static Future<String?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;
    // `allowMalformed` so a non-text file ends up as an "invalid backup"
    // message rather than an exception.
    return utf8.decode(await file.readAsBytes(), allowMalformed: true);
  }
}
