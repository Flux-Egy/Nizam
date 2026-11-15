import 'package:flutter/services.dart';

/// Updates the Android home-screen widget (see `NizamWidget.kt`).
abstract final class HomeWidget {
  static const MethodChannel _channel = MethodChannel('nizam/system');

  static Future<void> update({
    required String title,
    required String subtitle,
  }) async {
    try {
      await _channel.invokeMethod<void>('updateWidget', {
        'title': title,
        'subtitle': subtitle,
      });
    } on PlatformException {
      // A widget that cannot refresh must never break the app.
    } on MissingPluginException {
      // Tests and other platforms have no widget.
    }
  }
}
