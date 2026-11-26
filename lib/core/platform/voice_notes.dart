import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Diary voice notes: m4a files in the app's private folder, named
/// `<entryId>_<millis>.m4a`. Recording and playback use Android's own
/// MediaRecorder and MediaPlayer (see `VoiceBridge.kt`).
abstract final class VoiceNotes {
  static const MethodChannel _channel = MethodChannel('nizam/voice');

  static Future<Directory> _dir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, 'voice_notes'));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  /// The voice note files of one diary entry, oldest first.
  static Future<List<File>> listFor(String entryId) async {
    try {
      final dir = await _dir();
      final files =
          dir
              .listSync()
              .whereType<File>()
              .where((f) => p.basename(f.path).startsWith('${entryId}_'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      return files;
    } catch (_) {
      return const [];
    }
  }

  /// Starts recording a new note. Returns its path, or null when the
  /// microphone permission was refused or recording could not start.
  static Future<String?> start(String entryId) async {
    try {
      final allowed =
          await _channel.invokeMethod<bool>('requestPermission') ?? false;
      if (!allowed) return null;
      final dir = await _dir();
      final path = p.join(
        dir.path,
        '${entryId}_${DateTime.now().millisecondsSinceEpoch}.m4a',
      );
      final ok = await _channel.invokeMethod<bool>('start', {'path': path});
      return ok == true ? path : null;
    } catch (_) {
      return null;
    }
  }

  /// Stops recording. Returns false (and removes the file) when nothing
  /// usable was recorded.
  static Future<bool> stop(String path) async {
    try {
      final ok = await _channel.invokeMethod<bool>('stop') ?? false;
      if (!ok) await _delete(path);
      return ok;
    } catch (_) {
      await _delete(path);
      return false;
    }
  }

  static Future<bool> play(String path) async {
    try {
      return await _channel.invokeMethod<bool>('play', {'path': path}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> stopPlay() async {
    try {
      await _channel.invokeMethod<void>('stopPlay');
    } catch (_) {}
  }

  static Future<void> _delete(String path) async {
    try {
      final f = File(path);
      if (f.existsSync()) await f.delete();
    } catch (_) {}
  }

  static Future<void> delete(String path) => _delete(path);

  /// Removes every voice note of a deleted entry.
  static Future<void> deleteAllFor(String entryId) async {
    for (final f in await listFor(entryId)) {
      await _delete(f.path);
    }
  }
}
