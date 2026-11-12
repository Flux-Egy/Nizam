import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads colours from the Android system.
///
/// Talks to a few lines of Kotlin in `MainActivity` over a method channel.
abstract final class SystemColors {
  static const MethodChannel _channel = MethodChannel('nizam/system');

  /// The accent colour Android derived from the user's wallpaper
  /// ("Material You"), as ARGB. Returns `null` on Android 11 and older, which
  /// have no such colour.
  static Future<int?> wallpaperAccent() async {
    try {
      final value = await _channel.invokeMethod<int>('wallpaperAccent');
      // Kotlin sends a signed 32-bit int; make it an unsigned ARGB value.
      return value == null ? null : value & 0xFFFFFFFF;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      // Running somewhere without the Android side (tests, other platforms).
      return null;
    }
  }
}

/// The wallpaper accent, or `null` when the phone does not provide one.
/// Invalidated when the app returns to the foreground, because the user may
/// have changed their wallpaper in the meantime.
final wallpaperAccentProvider = FutureProvider<int?>(
  (ref) => SystemColors.wallpaperAccent(),
);
