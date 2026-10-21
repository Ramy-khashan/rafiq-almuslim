package com.ramykhashan.rafiqalmuslim

import android.app.ActivityManager
import android.app.usage.UsageStatsManager
import android.content.ComponentName
import android.content.Intent
import android.hardware.GeomagneticField
import android.net.Uri
import android.os.Build
import android.provider.Settings
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts the audio_service engine (needed by just_audio_background) and a
 * small channel that reports system state relevant to prayer alarms and
 * deep-links into the right system settings screens.
 */
class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "manufacturer" -> result.success(Build.MANUFACTURER.lowercase())
                        "standbyBucket" -> result.success(standbyBucket())
                        "backgroundRestricted" -> result.success(backgroundRestricted())
                        "openAppBatterySettings" -> result.success(openAppBatterySettings())
                        "openAppNotificationSettings" -> result.success(openAppNotificationSettings())
                        "openChannelSettings" -> result.success(
                            openChannelSettings(call.argument<String>("channelId") ?: "")
                        )
                        "openExactAlarmSettings" -> result.success(openExactAlarmSettings())
                        "openBatterySettings" -> result.success(openBatterySettings())
                        "openAutostartSettings" -> result.success(openAutostartSettings())
                        "magneticDeclination" -> result.success(
                            magneticDeclination(
                                call.argument<Double>("lat") ?: 0.0,
                                call.argument<Double>("lng") ?: 0.0,
                                call.argument<Double>("alt") ?: 0.0,
                            )
                        )
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("system_channel", e.message, null)
                }
            }
    }

    /**
     * Degrees east of true north that magnetic north lies at this place and
     * time (World Magnetic Model shipped with the OS). The compass sensors
     * report magnetic north; adding this gives true north.
     */
    private fun magneticDeclination(lat: Double, lng: Double, alt: Double): Double =
        GeomagneticField(lat.toFloat(), lng.toFloat(), alt.toFloat(), System.currentTimeMillis())
            .declination.toDouble()

    private fun standbyBucket(): Int? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return null
        val usm = getSystemService(USAGE_STATS_SERVICE) as? UsageStatsManager ?: return null
        return usm.appStandbyBucket
    }

    /** True when the user set the app's battery usage to "Restricted". */
    private fun backgroundRestricted(): Boolean? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return null
        val am = getSystemService(ACTIVITY_SERVICE) as? ActivityManager ?: return null
        return am.isBackgroundRestricted
    }

    /**
     * The app's own battery page (Unrestricted / Optimized / Restricted) where
     * the system has one; otherwise the app details page, which links to it.
     */
    private fun openAppBatterySettings(): Boolean {
        val detail = Intent("android.settings.VIEW_ADVANCED_POWER_USAGE_DETAIL")
            .setData(Uri.parse("package:$packageName"))
        if (start(detail)) return true
        return openAppDetails()
    }

    private fun start(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (e: Exception) {
        false
    }

    private fun openAppDetails(): Boolean = start(
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
    )

    private fun openAppNotificationSettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val i = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            if (start(i)) return true
        }
        return openAppDetails()
    }

    private fun openChannelSettings(channelId: String): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && channelId.isNotEmpty()) {
            val i = Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                .putExtra(Settings.EXTRA_CHANNEL_ID, channelId)
            if (start(i)) return true
        }
        return openAppNotificationSettings()
    }

    private fun openExactAlarmSettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val i = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM)
                .setData(Uri.parse("package:$packageName"))
            if (start(i)) return true
        }
        return openAppDetails()
    }

    private fun openBatterySettings(): Boolean {
        if (start(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))) return true
        return openAppDetails()
    }

    /** Vendor "autostart / protected apps" screens; unknown ones just fail to start. */
    private fun openAutostartSettings(): Boolean {
        val targets = listOf(
            "com.miui.securitycenter" to "com.miui.permcenter.autostart.AutoStartManagementActivity",
            "com.huawei.systemmanager" to "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity",
            "com.huawei.systemmanager" to "com.huawei.systemmanager.optimize.process.ProtectActivity",
            "com.coloros.safecenter" to "com.coloros.safecenter.permission.startup.StartupAppListActivity",
            "com.oppo.safe" to "com.oppo.safe.permission.startup.StartupAppListActivity",
            "com.vivo.permissionmanager" to "com.vivo.permissionmanager.activity.BgStartUpManagerActivity",
            "com.iqoo.secure" to "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity",
            "com.samsung.android.lool" to "com.samsung.android.sm.battery.ui.BatteryActivity",
        )
        for ((pkg, cls) in targets) {
            if (start(Intent().setComponent(ComponentName(pkg, cls)))) return true
        }
        return openAppDetails()
    }

    companion object {
        private const val CHANNEL = "com.ramykhashan.quran_app/system"
    }
}
