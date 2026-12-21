package com.ramykhashan.azan_alarm

import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/**
 * Registered in every Flutter engine (the app and the WorkManager background
 * isolate), so prayer alarms can be rescheduled from both.
 */
class AzanAlarmPlugin :
    FlutterPlugin,
    MethodChannel.MethodCallHandler,
    ActivityAware,
    PluginRegistry.NewIntentListener {
    private lateinit var channel: MethodChannel
    private lateinit var ctx: Context
    private var activity: ActivityPluginBinding? = null

    /** The notification tap that launched the activity, until Dart takes it. */
    private var launchTap: Map<String, String>? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ctx = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "azan_alarm")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    // ── Notification taps (only the app's engine has an activity) ──────────

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding
        binding.addOnNewIntentListener(this)
        launchTap = takeTap(binding.activity.intent)
    }

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding
        binding.addOnNewIntentListener(this)
    }

    override fun onDetachedFromActivity() {
        activity?.removeOnNewIntentListener(this)
        activity = null
    }

    override fun onNewIntent(intent: Intent): Boolean {
        takeTap(intent)?.let { channel.invokeMethod("tapped", it) }
        return false
    }

    /** Reads and removes the tap extras, so a recreated activity won't reopen it. */
    private fun takeTap(intent: Intent?): Map<String, String>? {
        val title = intent?.getStringExtra(AzanNotifier.EXTRA_TAP_TITLE) ?: return null
        val tap = mapOf(
            "kind" to (intent.getStringExtra(AzanNotifier.EXTRA_TAP_KIND) ?: ""),
            "title" to title,
            "body" to (intent.getStringExtra(AzanNotifier.EXTRA_TAP_BODY) ?: ""),
        )
        intent.removeExtra(AzanNotifier.EXTRA_TAP_KIND)
        intent.removeExtra(AzanNotifier.EXTRA_TAP_TITLE)
        intent.removeExtra(AzanNotifier.EXTRA_TAP_BODY)
        return tap
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "schedule" -> {
                    val raw = call.argument<List<Map<*, *>>>("alarms") ?: emptyList()
                    AzanNotifier.ensureChannels(ctx)
                    AzanScheduler.replaceAll(ctx, raw.map(AzanAlarm::fromMap))
                    result.success(AzanScheduler.pendingCount(ctx))
                }
                "cancelAll" -> {
                    AzanScheduler.cancelAll(ctx)
                    result.success(null)
                }
                "pendingCount" -> result.success(AzanScheduler.pendingCount(ctx))
                "preview" -> {
                    val sound = call.argument<String>("sound") ?: "raw:azan"
                    val volume = call.argument<Double>("volume") ?: 1.0
                    AzanPlayer.play(ctx, sound, volume) {}
                    result.success(null)
                }
                "speak" -> {
                    val text = call.argument<String>("text") ?: ""
                    val volume = call.argument<Double>("volume") ?: 1.0
                    AzanSpeaker.speak(ctx, text, volume) { ok -> result.success(ok) }
                }
                "stopPreview" -> {
                    AzanPlayer.stop(ctx)
                    AzanSpeaker.stop(ctx)
                    result.success(null)
                }
                "isPreviewPlaying" -> result.success(AzanPlayer.isPlaying)
                "takeLaunchTap" -> {
                    result.success(launchTap)
                    launchTap = null
                }
                "arabicVoiceAvailable" -> AzanSpeaker.arabicAvailable(ctx) { result.success(it) }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("azan_alarm", e.message, null)
        }
    }
}
