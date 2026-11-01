package com.ramykhashan.azan_alarm

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/**
 * One scheduled alert: the azan at prayer time ([KIND_AZAN]) or the reminder
 * a few minutes before it ([KIND_PRE]).
 *
 * [sound] is `raw:<name>` (app resource), `file:<path>` (downloaded voice) or
 * null for a plain notification with the default sound. [volume] (0..1) sets
 * the alarm stream while it plays. A pre-alert with [voice] speaks [speech]
 * with the Arabic text-to-speech voice.
 */
data class AzanAlarm(
    val id: Int,
    val at: Long,
    val kind: String,
    val title: String,
    val body: String,
    val sound: String?,
    val volume: Double,
    val voice: Boolean,
    val speech: String?,
) {
    val isAzan get() = kind == KIND_AZAN

    fun toJson(): JSONObject = JSONObject()
        .put("id", id)
        .put("at", at)
        .put("kind", kind)
        .put("title", title)
        .put("body", body)
        .put("sound", sound ?: JSONObject.NULL)
        .put("volume", volume)
        .put("voice", voice)
        .put("speech", speech ?: JSONObject.NULL)

    companion object {
        const val KIND_AZAN = "azan"
        const val KIND_PRE = "pre"

        fun fromJson(o: JSONObject) = AzanAlarm(
            id = o.getInt("id"),
            at = o.getLong("at"),
            kind = o.optString("kind", KIND_AZAN),
            title = o.optString("title"),
            body = o.optString("body"),
            sound = if (o.isNull("sound")) null else o.optString("sound"),
            volume = o.optDouble("volume", 1.0),
            voice = o.optBoolean("voice", false),
            speech = if (o.isNull("speech")) null else o.optString("speech"),
        )

        fun fromMap(m: Map<*, *>) = AzanAlarm(
            id = (m["id"] as Number).toInt(),
            at = (m["at"] as Number).toLong(),
            kind = m["kind"] as? String ?: KIND_AZAN,
            title = m["title"] as? String ?: "",
            body = m["body"] as? String ?: "",
            sound = m["sound"] as? String,
            volume = (m["volume"] as? Number)?.toDouble() ?: 1.0,
            voice = m["voice"] as? Boolean ?: false,
            speech = m["speech"] as? String,
        )
    }
}

/** The scheduled alarms, kept so they survive reboots and app updates. */
object AzanStore {
    private const val PREFS = "azan_alarm_store"
    private const val KEY = "alarms"

    private fun prefs(ctx: Context) =
        ctx.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun all(ctx: Context): List<AzanAlarm> {
        val raw = prefs(ctx).getString(KEY, null) ?: return emptyList()
        return try {
            val arr = JSONArray(raw)
            (0 until arr.length()).map { AzanAlarm.fromJson(arr.getJSONObject(it)) }
        } catch (e: Exception) {
            emptyList()
        }
    }

    fun save(ctx: Context, alarms: List<AzanAlarm>) {
        val arr = JSONArray()
        alarms.forEach { arr.put(it.toJson()) }
        prefs(ctx).edit().putString(KEY, arr.toString()).apply()
    }

    fun find(ctx: Context, id: Int) = all(ctx).firstOrNull { it.id == id }
}
