package com.fluxegy.nizam

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The single Android screen that hosts the Flutter UI.
 *
 * It also answers the few questions Flutter cannot ask Android by itself,
 * over the "nizam/system" method channel (see lib/core/platform).
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "nizam/system")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // "Material You": the accent Android 12+ derives from the
                    // wallpaper. Older versions have none, so answer null.
                    "wallpaperAccent" ->
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            result.success(getColor(android.R.color.system_accent1_500))
                        } else {
                            result.success(null)
                        }
                    else -> result.notImplemented()
                }
            }
    }
}
