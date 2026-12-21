package com.ramykhashan.rafiqalmuslim

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * The launcher entry with the usual icon. It only forwards its intent (with
 * any notification-tap extras) to [MainActivity] and closes.
 *
 * The launcher entry is a real activity, not an activity-alias, because
 * `flutter run` looks for an `<activity>` with MAIN/LAUNCHER. For Ramadan
 * it is disabled and the RamadanIcon alias (to MainActivity) is enabled
 * instead; see MainActivity.setLauncherIcon.
 */
class LauncherActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startActivity(
            Intent(intent)
                .setClass(this, MainActivity::class.java)
                .addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                ),
        )
        finish()
        @Suppress("DEPRECATION")
        overridePendingTransition(0, 0)
    }
}
