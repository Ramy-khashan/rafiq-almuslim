package com.ramykhashan.azan_alarm

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build

/** Notification channels and builders for the azan and the reminders. */
object AzanNotifier {
    /** Silent: the azan / spoken reminder is played by the service itself. */
    const val CH_PLAYING = "azan_playing"

    /** Default notification sound: azan sound off, or a reminder without voice. */
    const val CH_ALERT = "prayer_alert"

    /** Created by the Flutter side; carries res/raw/azan.mp3 as its sound. */
    private const val CH_FLUTTER_AZAN = "prayer_azan_v2"

    private const val COLOR = 0xFF045C5D.toInt()

    const val EXTRA_TAP_KIND = "azan_alarm.tap_kind"
    const val EXTRA_TAP_TITLE = "azan_alarm.tap_title"
    const val EXTRA_TAP_BODY = "azan_alarm.tap_body"

    fun ensureChannels(ctx: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = ctx.getSystemService(NotificationManager::class.java)
        nm.createNotificationChannel(
            NotificationChannel(CH_PLAYING, "الأذان", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "إشعار الأذان أثناء تشغيله، مع زر الإيقاف"
                setSound(null, null)
            },
        )
        nm.createNotificationChannel(
            NotificationChannel(CH_ALERT, "تنبيهات الصلاة", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "تنبيه دخول الوقت وتنبيه ما قبل الصلاة بصوت الإشعارات"
            },
        )
    }

    fun build(ctx: Context, a: AzanAlarm, channel: String, ongoing: Boolean): Notification {
        val b = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(ctx, channel)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(ctx).setPriority(Notification.PRIORITY_MAX)
        }
        b.setSmallIcon(appDrawable(ctx, "ic_stat_notification") ?: R.drawable.ic_stat_azan)
            .setColor(COLOR)
            .setContentTitle(a.title)
            .setContentText(a.body)
            .setStyle(Notification.BigTextStyle().bigText(a.body))
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setShowWhen(true)
            .setWhen(a.at)
            .setOngoing(ongoing)
            .setAutoCancel(!ongoing)
        appDrawable(ctx, "notification_logo")?.let {
            b.setLargeIcon(Icon.createWithResource(ctx, it))
        }
        if (ongoing) {
            // While it plays, tapping the notification, swiping it away or the
            // button all stop it; afterwards a tap opens the app.
            val stop = stopIntent(ctx, a.id)
            b.setContentIntent(stop)
            b.setDeleteIntent(stop)
            b.addAction(
                Notification.Action.Builder(
                    null,
                    if (a.isAzan) "إيقاف الأذان" else "إيقاف",
                    stop,
                ).build(),
            )
        } else {
            openApp(ctx, a)?.let { b.setContentIntent(it) }
        }
        return b.build()
    }

    fun post(ctx: Context, id: Int, n: Notification) {
        try {
            ctx.getSystemService(NotificationManager::class.java).notify(id, n)
        } catch (e: SecurityException) {
            // Notifications not allowed.
        }
    }

    /**
     * The service could not start (background limits): show the alert as a
     * normal notification, with the azan as its sound when that channel exists.
     */
    fun fallback(ctx: Context, a: AzanAlarm) {
        ensureChannels(ctx)
        var channel = CH_ALERT
        if (a.isAzan && a.sound != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = ctx.getSystemService(NotificationManager::class.java)
            if (nm.getNotificationChannel(CH_FLUTTER_AZAN) != null) channel = CH_FLUTTER_AZAN
        }
        post(ctx, a.id, build(ctx, a, channel, ongoing = false))
    }

    /** A drawable of the host app (its own logo icons), when it has one. */
    private fun appDrawable(ctx: Context, name: String): Int? =
        ctx.resources.getIdentifier(name, "drawable", ctx.packageName).takeIf { it != 0 }

    /** Opens the app on this alert's content (see [AzanAlarmPlugin]). */
    private fun openApp(ctx: Context, a: AzanAlarm): PendingIntent? {
        val launch = ctx.packageManager.getLaunchIntentForPackage(ctx.packageName) ?: return null
        launch.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        launch.putExtra(EXTRA_TAP_KIND, a.kind)
            .putExtra(EXTRA_TAP_TITLE, a.title)
            .putExtra(EXTRA_TAP_BODY, a.body)
        return PendingIntent.getActivity(
            ctx, a.id, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun stopIntent(ctx: Context, id: Int): PendingIntent = PendingIntent.getService(
        ctx,
        id,
        Intent(ctx, AzanService::class.java).setAction(AzanService.ACTION_STOP),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
}
