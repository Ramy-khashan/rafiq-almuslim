package com.ramykhashan.azan_alarm

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Registers the alarms with [AlarmManager]. Exact alarms when the user allows
 * them (they also let the azan service start from the background on Android
 * 12+); otherwise the inexact, Doze-tolerant variant.
 */
object AzanScheduler {
    const val ACTION_FIRE = "com.ramykhashan.azan_alarm.FIRE"
    const val EXTRA_ID = "id"

    /** Replaces everything scheduled with [alarms] (past ones are dropped). */
    fun replaceAll(ctx: Context, alarms: List<AzanAlarm>) {
        cancel(ctx, AzanStore.all(ctx))
        val now = System.currentTimeMillis()
        val future = alarms.filter { it.at > now }
        AzanStore.save(ctx, future)
        future.forEach { set(ctx, it) }
    }

    /** After a reboot or an app update: re-registers the stored future alarms. */
    fun restore(ctx: Context) {
        val now = System.currentTimeMillis()
        val future = AzanStore.all(ctx).filter { it.at > now }
        AzanStore.save(ctx, future)
        future.forEach { set(ctx, it) }
    }

    fun cancelAll(ctx: Context) {
        cancel(ctx, AzanStore.all(ctx))
        AzanStore.save(ctx, emptyList())
    }

    fun pendingCount(ctx: Context): Int {
        val now = System.currentTimeMillis()
        return AzanStore.all(ctx).count { it.at > now }
    }

    private fun pending(ctx: Context, id: Int, flags: Int): PendingIntent? {
        val intent = Intent(ctx, AzanReceiver::class.java)
            .setAction(ACTION_FIRE)
            .putExtra(EXTRA_ID, id)
        return PendingIntent.getBroadcast(
            ctx, id, intent, flags or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun set(ctx: Context, a: AzanAlarm) {
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pi = pending(ctx, a.id, PendingIntent.FLAG_UPDATE_CURRENT) ?: return
        val exact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || am.canScheduleExactAlarms()
        try {
            if (exact) {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, a.at, pi)
            } else {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, a.at, pi)
            }
        } catch (e: SecurityException) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, a.at, pi)
        }
    }

    private fun cancel(ctx: Context, alarms: List<AzanAlarm>) {
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.forEach { a ->
            pending(ctx, a.id, PendingIntent.FLAG_NO_CREATE)?.let {
                am.cancel(it)
                it.cancel()
            }
        }
    }
}
