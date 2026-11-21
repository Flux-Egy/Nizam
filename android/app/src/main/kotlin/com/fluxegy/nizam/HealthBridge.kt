package com.fluxegy.nizam

import android.Manifest
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.net.Uri
import android.os.Build
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.aggregate.AggregateMetric
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ActiveCaloriesBurnedRecord
import androidx.health.connect.client.records.DistanceRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.RestingHeartRateRecord
import androidx.health.connect.client.records.SleepSessionRecord
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.records.WeightRecord
import androidx.health.connect.client.request.AggregateGroupByPeriodRequest
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.time.Instant
import java.time.LocalDate
import java.time.LocalDateTime
import java.time.Period
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/**
 * Health data for Nizam, on the "nizam/health" channel:
 *
 * - Health Connect (read only): steps, distance, active calories and heart
 *   rate per day, sleep sessions and weigh-ins. Smartwatch apps (Samsung
 *   Health, Fitbit, Garmin Connect, Mi Fitness, Zepp…) write there, so this
 *   is how watch data reaches the app.
 * - The phone's own step counter sensor, as a fallback.
 *
 * Nothing is written and nothing leaves the phone.
 */
class HealthBridge(private val activity: Activity, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private var pendingPermission: MethodChannel.Result? = null
    private var pendingActivityRecognition: MethodChannel.Result? = null

    init {
        MethodChannel(messenger, "nizam/health").setMethodCallHandler(this)
    }

    private val permissions = setOf(
        HealthPermission.getReadPermission(StepsRecord::class),
        HealthPermission.getReadPermission(DistanceRecord::class),
        HealthPermission.getReadPermission(ActiveCaloriesBurnedRecord::class),
        HealthPermission.getReadPermission(HeartRateRecord::class),
        HealthPermission.getReadPermission(RestingHeartRateRecord::class),
        HealthPermission.getReadPermission(SleepSessionRecord::class),
        HealthPermission.getReadPermission(WeightRecord::class),
    )

    private val contract = PermissionController.createRequestPermissionResultContract()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> result.success(status())
            "requestPermissions" -> requestPermissions(result)
            "grantedPermissions" -> withClient(result) { client ->
                result.success(granted(client).map { shortName(it) })
            }
            "readDays" -> withClient(result) { client ->
                result.success(readDays(client, call.argument<Int>("days") ?: 7))
            }
            "readSleep" -> withClient(result) { client ->
                result.success(readSleep(client, call.argument<Int>("days") ?: 7))
            }
            "readWeights" -> withClient(result) { client ->
                result.success(readWeights(client, call.argument<Int>("days") ?: 30))
            }
            "openHealthConnect" -> {
                openHealthConnect()
                result.success(null)
            }
            "sensorAvailable" -> result.success(stepSensor() != null)
            "requestActivityRecognition" -> requestActivityRecognition(result)
            "sensorSteps" -> readSensor(result)
            else -> result.notImplemented()
        }
    }

    // ── Health Connect ──────────────────────────────────────────────────────

    private fun status(): String = when (HealthConnectClient.getSdkStatus(activity)) {
        HealthConnectClient.SDK_AVAILABLE -> "available"
        HealthConnectClient.SDK_UNAVAILABLE_PROVIDER_UPDATE_REQUIRED -> "update_required"
        else -> "unavailable"
    }

    private fun withClient(
        result: MethodChannel.Result,
        block: suspend (HealthConnectClient) -> Unit,
    ) {
        if (status() != "available") {
            result.error("unavailable", "Health Connect is not available", null)
            return
        }
        val client = HealthConnectClient.getOrCreate(activity)
        scope.launch {
            try {
                block(client)
            } catch (e: Exception) {
                result.error("health_error", e.message, null)
            }
        }
    }

    private suspend fun granted(client: HealthConnectClient): Set<String> =
        client.permissionController.getGrantedPermissions().intersect(permissions)

    /** "android.permission.health.READ_STEPS" → "steps". */
    private fun shortName(permission: String): String =
        permission.substringAfterLast(".READ_").lowercase()

    private fun requestPermissions(result: MethodChannel.Result) {
        if (status() != "available") {
            result.error("unavailable", "Health Connect is not available", null)
            return
        }
        pendingPermission?.success(null)
        pendingPermission = result
        try {
            activity.startActivityForResult(
                contract.createIntent(activity, permissions),
                HEALTH_PERMISSION_REQUEST,
            )
        } catch (e: ActivityNotFoundException) {
            pendingPermission = null
            result.error("unavailable", e.message, null)
        }
    }

    /** Forwarded from MainActivity. Returns true if it was ours. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != HEALTH_PERMISSION_REQUEST) return false
        val result = pendingPermission ?: return true
        pendingPermission = null
        val grantedNow = contract.parseResult(resultCode, data)
        result.success(grantedNow.intersect(permissions).map { shortName(it) })
        return true
    }

    /** Per-day totals for the last [days] days, today included. */
    private suspend fun readDays(client: HealthConnectClient, days: Int): List<Map<String, Any?>> {
        val grantedNow = granted(client)
        val start = LocalDate.now().minusDays((days - 1).toLong()).atStartOfDay()
        val end = LocalDateTime.now()
        val filter = TimeRangeFilter.between(start, end)
        val rows = linkedMapOf<String, MutableMap<String, Any?>>()

        // Each metric is read on its own, so a missing permission for one
        // (or a source that does not record it) never hides the others.
        suspend fun <T : Any> read(
            permission: String,
            metric: AggregateMetric<T>,
            key: String,
            convert: (T) -> Any,
        ) {
            if (permission !in grantedNow) return
            val groups = client.aggregateGroupByPeriod(
                AggregateGroupByPeriodRequest(setOf(metric), filter, Period.ofDays(1)),
            )
            for (group in groups) {
                val value = group.result.get(metric) ?: continue
                val day = group.startTime.toLocalDate().toString()
                rows.getOrPut(day) { mutableMapOf<String, Any?>("date" to day) }[key] = convert(value)
            }
        }

        read(HealthPermission.getReadPermission(StepsRecord::class), StepsRecord.COUNT_TOTAL, "steps") {
            it.toInt()
        }
        read(HealthPermission.getReadPermission(DistanceRecord::class), DistanceRecord.DISTANCE_TOTAL, "distanceM") {
            it.inMeters
        }
        read(
            HealthPermission.getReadPermission(ActiveCaloriesBurnedRecord::class),
            ActiveCaloriesBurnedRecord.ACTIVE_CALORIES_TOTAL,
            "activeKcal",
        ) { it.inKilocalories.toInt() }
        read(HealthPermission.getReadPermission(HeartRateRecord::class), HeartRateRecord.BPM_AVG, "avgHr") {
            it.toInt()
        }
        read(
            HealthPermission.getReadPermission(RestingHeartRateRecord::class),
            RestingHeartRateRecord.BPM_AVG,
            "restingHr",
        ) { it.toInt() }
        return rows.values.toList()
    }

    /** Sleep sessions ending in the last [days] days. */
    private suspend fun readSleep(client: HealthConnectClient, days: Int): List<Map<String, Any?>> {
        if (HealthPermission.getReadPermission(SleepSessionRecord::class) !in granted(client)) {
            return emptyList()
        }
        val since = Instant.now().minusSeconds(days * 86_400L)
        val response = client.readRecords(
            ReadRecordsRequest(SleepSessionRecord::class, TimeRangeFilter.after(since)),
        )
        return response.records.map {
            mapOf(
                "start" to it.startTime.toEpochMilli(),
                "end" to it.endTime.toEpochMilli(),
                "source" to it.metadata.dataOrigin.packageName,
            )
        }
    }

    /** Weigh-ins in the last [days] days. */
    private suspend fun readWeights(client: HealthConnectClient, days: Int): List<Map<String, Any?>> {
        if (HealthPermission.getReadPermission(WeightRecord::class) !in granted(client)) {
            return emptyList()
        }
        val since = Instant.now().minusSeconds(days * 86_400L)
        val response = client.readRecords(
            ReadRecordsRequest(WeightRecord::class, TimeRangeFilter.after(since)),
        )
        return response.records.map {
            mapOf(
                "time" to it.time.toEpochMilli(),
                "kg" to it.weight.inKilograms,
                "source" to it.metadata.dataOrigin.packageName,
            )
        }
    }

    /** Health Connect's own screen, or its Play Store page if missing. */
    private fun openHealthConnect() {
        // Health Connect's settings screen: part of the system from Android
        // 14, a separate app before.
        val action = if (Build.VERSION.SDK_INT >= 34) {
            "android.health.connect.action.HEALTH_HOME_SETTINGS"
        } else {
            "androidx.health.ACTION_HEALTH_CONNECT_SETTINGS"
        }
        val store = Intent(
            Intent.ACTION_VIEW,
            Uri.parse("market://details?id=com.google.android.apps.healthdata"),
        )
        // Missing or too old: its store page installs or updates it.
        val target = if (status() == "available") Intent(action) else store
        try {
            activity.startActivity(target)
        } catch (_: ActivityNotFoundException) {
            try {
                activity.startActivity(store)
            } catch (_: ActivityNotFoundException) {
            }
        }
    }

    // ── Phone step sensor (fallback) ────────────────────────────────────────

    private fun stepSensor(): Sensor? =
        (activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager)
            .getDefaultSensor(Sensor.TYPE_STEP_COUNTER)

    private fun hasActivityRecognition(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
            activity.checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) ==
            PackageManager.PERMISSION_GRANTED

    private fun requestActivityRecognition(result: MethodChannel.Result) {
        if (hasActivityRecognition()) {
            result.success(true)
            return
        }
        pendingActivityRecognition?.success(false)
        pendingActivityRecognition = result
        activity.requestPermissions(
            arrayOf(Manifest.permission.ACTIVITY_RECOGNITION),
            ACTIVITY_RECOGNITION_REQUEST,
        )
    }

    /** Forwarded from MainActivity. Returns true if it was ours. */
    fun onRequestPermissionsResult(requestCode: Int): Boolean {
        if (requestCode != ACTIVITY_RECOGNITION_REQUEST) return false
        pendingActivityRecognition?.success(hasActivityRecognition())
        pendingActivityRecognition = null
        return true
    }

    /**
     * The step counter's total since the phone last started. Dart turns
     * the difference between two readings into steps for the day.
     */
    private fun readSensor(result: MethodChannel.Result) {
        val sensor = stepSensor()
        if (sensor == null || !hasActivityRecognition()) {
            result.success(null)
            return
        }
        val manager = activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        var answered = false
        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                if (answered) return
                answered = true
                manager.unregisterListener(this)
                result.success(event.values[0].toLong())
            }

            override fun onAccuracyChanged(s: Sensor?, accuracy: Int) {}
        }
        manager.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_NORMAL)
        // The sensor reports on the next step or within a few seconds; never
        // leave Dart waiting forever.
        activity.window.decorView.postDelayed({
            if (!answered) {
                answered = true
                manager.unregisterListener(listener)
                result.success(null)
            }
        }, 5_000)
    }

    fun dispose() = scope.cancel()

    private companion object {
        const val HEALTH_PERMISSION_REQUEST = 4301
        const val ACTIVITY_RECOGNITION_REQUEST = 4302
    }
}
