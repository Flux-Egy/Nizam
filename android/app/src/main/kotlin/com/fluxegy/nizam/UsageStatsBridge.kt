package com.fluxegy.nizam

import android.app.AppOpsManager
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Process
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

/**
 * Today's screen time, on the "nizam/usage" channel.
 *
 * Android keeps per-app usage behind a special access grant, not a runtime
 * permission: the user turns it on for Nizam in the system settings
 * (`openSettings` takes them there). Once granted, `readDay` returns the
 * total foreground minutes since midnight and the five most-used launchable
 * apps. Everything stays on the phone.
 */
class UsageStatsBridge(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "nizam/usage")

    init {
        channel.setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "hasPermission" -> result.success(hasPermission())
            "openSettings" -> {
                val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                context.startActivity(intent)
                result.success(null)
            }
            "readDay" -> result.success(readDay())
            else -> result.notImplemented()
        }
    }

    private fun hasPermission(): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.unsafeCheckOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            context.packageName,
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun readDay(): Map<String, Any> {
        if (!hasPermission()) return mapOf("granted" to false)
        val start = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }.timeInMillis
        val now = System.currentTimeMillis()
        val stats = (context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager)
            .queryUsageStats(UsageStatsManager.INTERVAL_DAILY, start, now)
            .filter { it.totalTimeInForeground > 0 }

        // Labels need package visibility; the manifest asks for launchable
        // apps, which is also what the user thinks of as "screen time".
        val pm = context.packageManager
        val launchable = pm.queryIntentActivities(
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER),
            PackageManager.MATCH_ALL,
        ).map { it.activityInfo.packageName }.toSet()

        var totalMinutes = 0L
        val apps = mutableListOf<Map<String, Any>>()
        for (stat in stats) {
            val minutes = stat.totalTimeInForeground / 60000
            totalMinutes += minutes
            if (stat.packageName !in launchable || minutes < 1) continue
            val label = try {
                pm.getApplicationLabel(pm.getApplicationInfo(stat.packageName, 0)).toString()
            } catch (_: PackageManager.NameNotFoundException) {
                stat.packageName
            }
            apps.add(mapOf("label" to label, "minutes" to minutes))
        }
        apps.sortByDescending { it["minutes"] as Long }
        return mapOf(
            "granted" to true,
            "totalMinutes" to totalMinutes,
            "apps" to apps.take(5),
        )
    }

    fun dispose() = channel.setMethodCallHandler(null)
}
