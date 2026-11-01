package com.ramykhashan.azan_alarm

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.speech.tts.Voice
import java.io.File
import java.util.Locale

/** Audio shared by the azan player and the spoken reminder. */
object AzanAudio {
    val attributes: AudioAttributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_ALARM)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()

    private var savedVolume: Int? = null
    private var focus: AudioFocusRequest? = null

    private fun am(ctx: Context) = ctx.getSystemService(Context.AUDIO_SERVICE) as AudioManager

    /**
     * Sound is played only when the phone rings normally and no call is
     * active: silent / vibrate mode and calls are respected.
     */
    fun audible(ctx: Context): Boolean {
        val am = am(ctx)
        return am.ringerMode == AudioManager.RINGER_MODE_NORMAL &&
            am.mode == AudioManager.MODE_NORMAL
    }

    /** Sets the alarm stream to [volume] (0..1), remembering the user's level. */
    fun begin(ctx: Context, volume: Double) {
        val am = am(ctx)
        try {
            val max = am.getStreamMaxVolume(AudioManager.STREAM_ALARM)
            if (savedVolume == null) savedVolume = am.getStreamVolume(AudioManager.STREAM_ALARM)
            val target = (volume.coerceIn(0.0, 1.0) * max).toInt().coerceIn(1, max)
            am.setStreamVolume(AudioManager.STREAM_ALARM, target, 0)
        } catch (e: Exception) {
            // Do-not-disturb can forbid volume changes: play at the current level.
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                .setAudioAttributes(attributes)
                .build()
            focus = req
            am.requestAudioFocus(req)
        }
    }

    /** Restores the user's alarm volume and releases audio focus. */
    fun end(ctx: Context) {
        val am = am(ctx)
        savedVolume?.let {
            try {
                am.setStreamVolume(AudioManager.STREAM_ALARM, it, 0)
            } catch (e: Exception) {
            }
        }
        savedVolume = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let { am.abandonAudioFocusRequest(it) }
        }
        focus = null
    }

    fun uriFor(ctx: Context, sound: String): Uri? = when {
        sound.startsWith("raw:") -> {
            val id = ctx.resources.getIdentifier(sound.removePrefix("raw:"), "raw", ctx.packageName)
            if (id == 0) null else Uri.parse("android.resource://${ctx.packageName}/$id")
        }
        sound.startsWith("file:") -> File(sound.removePrefix("file:")).takeIf { it.exists() }?.let(Uri::fromFile)
        sound == "system:notification" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        else -> null
    }
}

/** Plays one sound on the alarm stream; [stop] ends it early. */
object AzanPlayer {
    private var player: MediaPlayer? = null
    private var onDone: (() -> Unit)? = null

    fun play(ctx: Context, sound: String, volume: Double, done: () -> Unit) {
        stop(ctx)
        val app = ctx.applicationContext
        // A deleted download falls back to the bundled azan.
        val uri = AzanAudio.uriFor(app, sound) ?: AzanAudio.uriFor(app, "raw:azan")
        if (uri == null) {
            done()
            return
        }
        onDone = done
        AzanAudio.begin(app, volume)
        try {
            player = MediaPlayer().apply {
                setAudioAttributes(AzanAudio.attributes)
                setWakeMode(app, PowerManager.PARTIAL_WAKE_LOCK)
                setDataSource(app, uri)
                setOnCompletionListener { stop(app) }
                setOnErrorListener { _, _, _ ->
                    stop(app)
                    true
                }
                prepare()
                start()
            }
        } catch (e: Exception) {
            stop(app)
        }
    }

    val isPlaying get() = player != null

    /** Stops playback (if any), restores the volume and calls the done callback. */
    fun stop(ctx: Context) {
        val p = player
        player = null
        if (p != null) {
            try {
                p.stop()
            } catch (e: Exception) {
            }
            p.release()
            AzanAudio.end(ctx.applicationContext)
        }
        val d = onDone
        onDone = null
        d?.invoke()
    }
}

/** Speaks a short Arabic reminder with the device's text-to-speech voice. */
object AzanSpeaker {
    private val main = Handler(Looper.getMainLooper())
    private var tts: TextToSpeech? = null
    private var finish: ((Boolean) -> Unit)? = null

    fun speak(ctx: Context, text: String, volume: Double, done: (Boolean) -> Unit) {
        stop(ctx)
        val app = ctx.applicationContext
        var ended = false
        val holder = arrayOfNulls<TextToSpeech>(1)
        lateinit var end: (Boolean) -> Unit
        end = { ok ->
            main.post {
                if (!ended) {
                    ended = true
                    AzanAudio.end(app)
                    // Only this utterance's engine: a newer one may be running.
                    holder[0]?.shutdown()
                    if (tts === holder[0]) tts = null
                    if (finish === end) finish = null
                    done(ok)
                }
            }
        }
        finish = end
        holder[0] = TextToSpeech(app) { status ->
            val t = holder[0]
            if (status != TextToSpeech.SUCCESS || t == null) {
                end(false)
                return@TextToSpeech
            }
            val lang = t.setLanguage(Locale("ar"))
            if (lang == TextToSpeech.LANG_MISSING_DATA || lang == TextToSpeech.LANG_NOT_SUPPORTED) {
                end(false)
                return@TextToSpeech
            }
            t.setAudioAttributes(AzanAudio.attributes)
            t.setSpeechRate(0.9f)
            // A man's voice; when the engine has none, a lower pitch instead.
            val male = maleArabicVoice(t)
            if (male != null) t.voice = male else t.setPitch(0.75f)
            t.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}
                override fun onDone(utteranceId: String?) = end(true)

                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) = end(false)
            })
            AzanAudio.begin(app, volume)
            if (t.speak(text, TextToSpeech.QUEUE_FLUSH, null, "azan_pre") != TextToSpeech.SUCCESS) {
                end(false)
            }
        }
        tts = holder[0]
        main.postDelayed({ end(true) }, 25_000)
    }

    fun stop(ctx: Context) {
        tts?.stop()
        finish?.invoke(true)
    }

    /**
     * An installed Arabic male voice. Engines don't report gender, so it is
     * read from the voice name: an explicit "male" tag, Samsung's `…m00`
     * names, or Google's male Arabic voices (`ar-xa-x-ard` / `ar-xa-x-are`).
     */
    private fun maleArabicVoice(t: TextToSpeech): Voice? {
        val arabic = try {
            t.voices.orEmpty().filter {
                it.locale.language == "ar" &&
                    !it.features.orEmpty().contains(TextToSpeech.Engine.KEY_FEATURE_NOT_INSTALLED)
            }
        } catch (e: Exception) {
            return null
        }
        fun isMale(v: Voice): Boolean {
            val tags = (v.name + " " + v.features.orEmpty().joinToString(" ")).lowercase()
            return (Regex("\\bmale\\b").containsMatchIn(tags)) ||
                Regex("smtm\\d").containsMatchIn(tags) ||
                Regex("ar-xa-x-ar[de]").containsMatchIn(tags)
        }
        // Prefer voices that work offline: alerts often fire without a network.
        return arabic.filter(::isMale).minByOrNull { if (it.isNetworkConnectionRequired) 1 else 0 }
    }

    /** True when an Arabic voice is installed and usable. */
    fun arabicAvailable(ctx: Context, result: (Boolean) -> Unit) {
        val holder = arrayOfNulls<TextToSpeech>(1)
        var answered = false
        val answer: (Boolean) -> Unit = { ok ->
            main.post {
                if (!answered) {
                    answered = true
                    holder[0]?.shutdown()
                    result(ok)
                }
            }
        }
        holder[0] = TextToSpeech(ctx.applicationContext) { status ->
            val t = holder[0]
            if (status != TextToSpeech.SUCCESS || t == null) {
                answer(false)
            } else {
                val r = t.isLanguageAvailable(Locale("ar"))
                answer(r >= TextToSpeech.LANG_AVAILABLE)
            }
        }
        main.postDelayed({ answer(false) }, 8_000)
    }
}
