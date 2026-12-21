package com.ramykhashan.azan_alarm

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import org.json.JSONObject

/**
 * Plays one alert in the foreground: the azan (chosen voice and volume) or the
 * spoken reminder before the prayer. The notification stays after it ends.
 *
 * Each alert gets a generation number; callbacks from an alert that was
 * replaced or stopped carry an old number and are ignored.
 */
class AzanService : Service() {
    private var current: AzanAlarm? = null
    private var currentOngoing = false
    private var generation = 0

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_PLAY -> {
                val alarm = intent.getStringExtra(EXTRA_ALARM)
                    ?.let { AzanAlarm.fromJson(JSONObject(it)) }
                if (alarm == null) {
                    stopSelf()
                } else {
                    begin(alarm)
                }
            }
            ACTION_STOP -> {
                val gen = generation
                AzanPlayer.stop(this)
                AzanSpeaker.stop(this)
                finish(gen)
            }
            else -> if (current == null) stopSelf()
        }
        return START_NOT_STICKY
    }

    private fun begin(a: AzanAlarm) {
        // A new alert while another plays: leave the old one as a plain notification.
        current?.let { old ->
            if (currentOngoing) {
                AzanNotifier.post(this, old.id, AzanNotifier.build(this, old, AzanNotifier.CH_PLAYING, false))
            }
        }
        val gen = ++generation
        AzanPlayer.stop(this)
        AzanSpeaker.stop(this)

        AzanNotifier.ensureChannels(this)
        val audible = AzanAudio.audible(this)
        val playAzan = a.isAzan && a.sound != null && audible
        val speak = !a.isAzan && a.voice && audible
        val ongoing = playAzan || speak
        val channel = if (ongoing) AzanNotifier.CH_PLAYING else AzanNotifier.CH_ALERT
        current = a
        currentOngoing = ongoing

        val n = AzanNotifier.build(this, a, channel, ongoing)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(a.id, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
            } else {
                startForeground(a.id, n)
            }
        } catch (e: Exception) {
            current = null
            AzanNotifier.fallback(this, a)
            stopSelf()
            return
        }

        when {
            playAzan -> AzanPlayer.play(this, a.sound!!, a.volume) { finish(gen) }
            speak -> AzanSpeaker.speak(this, a.speech ?: a.title, a.volume) { ok ->
                if (ok || gen != generation) {
                    finish(gen)
                } else {
                    // No Arabic voice installed: a short notification sound instead.
                    AzanPlayer.play(this, "system:notification", a.volume) { finish(gen) }
                }
            }
            else -> finish(gen)
        }
    }

    private fun finish(gen: Int) {
        if (gen != generation) return
        val a = current
        val wasOngoing = currentOngoing
        current = null
        currentOngoing = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_DETACH)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(false)
        }
        if (a != null && wasOngoing) {
            // Keep the alert visible, without the stop button.
            AzanNotifier.post(this, a.id, AzanNotifier.build(this, a, AzanNotifier.CH_PLAYING, false))
        }
        stopSelf()
    }

    override fun onDestroy() {
        AzanPlayer.stop(this)
        AzanSpeaker.stop(this)
        super.onDestroy()
    }

    companion object {
        const val ACTION_PLAY = "com.ramykhashan.azan_alarm.PLAY"
        const val ACTION_STOP = "com.ramykhashan.azan_alarm.STOP"
        private const val EXTRA_ALARM = "alarm"

        fun start(ctx: Context, a: AzanAlarm) {
            val i = Intent(ctx, AzanService::class.java)
                .setAction(ACTION_PLAY)
                .putExtra(EXTRA_ALARM, a.toJson().toString())
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    ctx.startForegroundService(i)
                } else {
                    ctx.startService(i)
                }
            } catch (e: Exception) {
                AzanNotifier.fallback(ctx, a)
            }
        }
    }
}
