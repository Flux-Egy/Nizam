import 'dart:convert';

import 'package:crypto/crypto.dart';

class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.day,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.title = '',
    this.mood,
    this.pinned = false,
  });

  final String id;
  final DateTime day;
  final String title;
  final String body;
  final int? mood;
  final bool pinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get wordCount =>
      body.trim().isEmpty ? 0 : body.trim().split(RegExp(r'\s+')).length;
}

/// The diary PIN is never stored, only a salted SHA-256 of it.
abstract final class PinHasher {
  static String hash(String pin, String salt) =>
      sha256.convert(utf8.encode('nizam-diary:$salt:$pin')).toString();

  static bool isValidPin(String pin) =>
      pin.length >= 4 && pin.length <= 8 && int.tryParse(pin) != null;
}
