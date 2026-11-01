package com.ramykhashan.azan_alarm

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Registered in every Flutter engine (the app and the WorkManager background
 * isolate), so prayer alarms can be rescheduled from both.
 */
class AzanAlarmPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var ctx: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ctx = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "azan_alarm")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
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
                "arabicVoiceAvailable" -> AzanSpeaker.arabicAvailable(ctx) { result.success(it) }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("azan_alarm", e.message, null)
        }
    }
}
