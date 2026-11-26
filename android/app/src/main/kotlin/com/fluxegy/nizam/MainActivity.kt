package com.fluxegy.nizam

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.Looper
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * The single Android screen that hosts the Flutter UI.
 *
 * It also answers the few questions Flutter cannot ask Android by itself,
 * over the "nizam/system" method channel (see lib/core/platform).
 */
class MainActivity : FlutterFragmentActivity() {
    /** The Dart call waiting for the location permission prompt. */
    private var pendingLocation: MethodChannel.Result? = null

    /** Steps and smartwatch data (Health Connect, step sensor). */
    private var health: HealthBridge? = null

    /** Diary voice notes. */
    private var voice: VoiceBridge? = null

    /** Screen time (UsageStats). */
    private var usage: UsageStatsBridge? = null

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
                    // One reading of the phone's position, for prayer times.
                    "currentLocation" -> currentLocation(result)
                    // New text for the home-screen widget.
                    "updateWidget" -> {
                        NizamWidget.save(
                            this,
                            call.argument<String>("title") ?: "",
                            call.argument<String>("subtitle") ?: "",
                            call.argument<String>("tasks") ?: "",
                        )
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "nizam/compass")
            .setStreamHandler(CompassStream())
        health = HealthBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        usage = UsageStatsBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        voice = VoiceBridge(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (health?.onActivityResult(requestCode, resultCode, data) == true) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        health?.dispose()
        usage?.dispose()
        voice?.dispose()
        super.onDestroy()
    }

    /**
     * The phone's heading, for the Qibla compass: degrees clockwise from
     * true north, plus the sensor's accuracy (0 = unreliable … 3 = high), as
     * long as Dart listens. The magnetic declination at the location Dart
     * passes in is added, so the result points at true (map) north.
     */
    private inner class CompassStream : EventChannel.StreamHandler {
        private var listener: SensorEventListener? = null

        private val sensors get() = getSystemService(SENSOR_SERVICE) as SensorManager

        override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
            val sensor = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
            if (sensor == null) {
                events.error("no_sensor", "This phone has no compass", null)
                return
            }
            val args = arguments as? Map<*, *>
            val lat = (args?.get("latitude") as? Number)?.toFloat() ?: 0f
            val lng = (args?.get("longitude") as? Number)?.toFloat() ?: 0f
            val declination =
                GeomagneticField(lat, lng, 0f, System.currentTimeMillis()).declination
            val rotation = FloatArray(9)
            val orientation = FloatArray(3)
            var accuracy = SensorManager.SENSOR_STATUS_ACCURACY_MEDIUM

            listener = object : SensorEventListener {
                override fun onSensorChanged(event: SensorEvent) {
                    SensorManager.getRotationMatrixFromVector(rotation, event.values)
                    SensorManager.getOrientation(rotation, orientation)
                    val azimuth = Math.toDegrees(orientation[0].toDouble()) + declination
                    events.success(
                        mapOf(
                            "heading" to (azimuth + 360.0) % 360.0,
                            "accuracy" to accuracy,
                        ),
                    )
                }

                override fun onAccuracyChanged(sensor: Sensor?, value: Int) {
                    accuracy = value
                }
            }
            sensors.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_UI)
        }

        override fun onCancel(arguments: Any?) {
            listener?.let { sensors.unregisterListener(it) }
            listener = null
        }
    }

    private fun hasLocationPermission() =
        checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED

    private fun currentLocation(result: MethodChannel.Result) {
        if (hasLocationPermission()) {
            readLocation(OnceResult(result))
            return
        }
        // A second request while the prompt is open replaces the first.
        pendingLocation?.success(null)
        pendingLocation = result
        requestPermissions(
            arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION),
            LOCATION_REQUEST,
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (health?.onRequestPermissionsResult(requestCode) == true) return
        if (voice?.onRequestPermissionsResult(requestCode) == true) return
        if (requestCode != LOCATION_REQUEST) return
        val result = pendingLocation ?: return
        pendingLocation = null
        if (hasLocationPermission()) {
            readLocation(OnceResult(result))
        } else {
            result.success(null)
        }
    }

    /**
     * Answers with a recent cached position if there is one, otherwise asks
     * the network provider for a fresh fix. Coarse location is plenty for
     * prayer times, and it works indoors without GPS.
     */
    private fun readLocation(result: OnceResult) {
        val manager = getSystemService(LOCATION_SERVICE) as LocationManager
        val providers = try {
            manager.getProviders(true)
        } catch (e: SecurityException) {
            emptyList()
        }
        val cached = providers
            .mapNotNull { provider ->
                try {
                    manager.getLastKnownLocation(provider)
                } catch (e: SecurityException) {
                    null
                }
            }
            .maxByOrNull { it.time }

        if (cached != null && System.currentTimeMillis() - cached.time < MAX_CACHED_AGE_MS) {
            result.send(cached)
            return
        }

        val provider = when {
            LocationManager.NETWORK_PROVIDER in providers -> LocationManager.NETWORK_PROVIDER
            LocationManager.GPS_PROVIDER in providers -> LocationManager.GPS_PROVIDER
            else -> {
                // Location is switched off: an old reading beats nothing.
                result.send(cached)
                return
            }
        }

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                manager.getCurrentLocation(provider, null, mainExecutor) { location ->
                    result.send(location ?: cached)
                }
            } else {
                @Suppress("DEPRECATION")
                manager.requestSingleUpdate(
                    provider,
                    object : LocationListener {
                        override fun onLocationChanged(location: Location) {
                            result.send(location)
                        }

                        // Old Android versions call these without a default
                        // implementation, so they must exist.
                        @Deprecated("Deprecated in Android")
                        override fun onStatusChanged(p: String?, s: Int, e: Bundle?) {}

                        override fun onProviderEnabled(provider: String) {}

                        override fun onProviderDisabled(provider: String) {
                            result.send(cached)
                        }
                    },
                    Looper.getMainLooper(),
                )
            }
        } catch (e: SecurityException) {
            result.send(cached)
        } catch (e: IllegalArgumentException) {
            result.send(cached)
        }
    }

    /** Wraps a channel result so it is answered at most once. */
    private class OnceResult(private val result: MethodChannel.Result) {
        private var done = false

        fun send(location: Location?) {
            if (done) return
            done = true
            result.success(
                location?.let {
                    mapOf("latitude" to it.latitude, "longitude" to it.longitude)
                },
            )
        }
    }

    private companion object {
        const val LOCATION_REQUEST = 4201
        const val MAX_CACHED_AGE_MS = 6 * 60 * 60 * 1000L
    }
}
