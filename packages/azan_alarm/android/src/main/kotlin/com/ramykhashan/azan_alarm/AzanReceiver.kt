package com.ramykhashan.azan_alarm

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Fires an alarm, or re-registers them all after a reboot / app update. */
class AzanReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent) {
        if (intent.action == AzanScheduler.ACTION_FIRE) {
            val id = intent.getIntExtra(AzanScheduler.EXTRA_ID, -1)
            val alarm = AzanStore.find(ctx, id) ?: return
            // Delivered far too late (device was off): an azan now would be wrong.
            if (System.currentTimeMillis() - alarm.at > STALE_MS) return
            AzanService.start(ctx, alarm)
        } else {
            AzanScheduler.restore(ctx)
        }
    }

    companion object {
        private const val STALE_MS = 10 * 60 * 1000L
    }
}
