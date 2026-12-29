package com.nb.trainswitcher

import android.content.Context
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.os.SystemClock
import android.speech.tts.TextToSpeech
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.concurrent.atomic.AtomicInteger

/**
 * The phone's own voice for the station announcements.
 *
 * Every call to the voice service waits for another process, which on a slow phone takes seconds. So the service is
 * started only when a ride first needs it, and every call runs on a thread of its own: the game (Flutter runs on the
 * main thread) never waits for it. The flutter_tts plugin did both on the main thread at every start of the app, and
 * the game stopped responding (ANR, Crashlytics 27.12.).
 */
class Voice(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "trainswitcher/voice")
    private val thread = HandlerThread("voice").apply { start() }
    private val handler = Handler(thread.looper)

    /** Grows with every request and every stop: an announcement that is no longer the latest one is not spoken. */
    private val latest = AtomicInteger()

    // only on the voice thread
    private var tts: TextToSpeech? = null
    private var ready = false
    private var waiting: (() -> Unit)? = null

    /** Languages asked before: the voice for each, or null when the phone has none close enough. */
    private val locales = HashMap<String, Locale?>()

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "prepare" -> run { start() }
                "speak" -> {
                    val language = call.argument<String>("language")!!
                    val text = call.argument<String>("text")!!
                    val id = latest.incrementAndGet()
                    val asked = SystemClock.elapsedRealtime()
                    run { whenReady { speak(language, text, id, asked) } }
                }
                "stop" -> {
                    latest.incrementAndGet()
                    run {
                        waiting = null
                        if (ready) tts?.stop()
                    }
                }
                else -> {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
            }
            result.success(null)
        }
    }

    /** The engine goes away: the service is let go. */
    fun close() {
        channel.setMethodCallHandler(null)
        latest.incrementAndGet()
        run {
            tts?.shutdown()
            tts = null
            ready = false
        }
        thread.quitSafely()
    }

    /** On the voice thread. A voice service that is broken or gone never breaks the game: the chime alone is fine. */
    private fun run(work: () -> Unit) {
        handler.post {
            try {
                work()
            } catch (_: Exception) {
            }
        }
    }

    private fun start() {
        if (tts != null) return
        // the answer comes on the main thread, possibly before the constructor returns
        tts = TextToSpeech(context) { status -> run { started(status == TextToSpeech.SUCCESS) } }
    }

    private fun started(ok: Boolean) {
        val next = waiting
        waiting = null
        if (tts == null) return
        if (!ok) {
            // the next announcement tries again
            tts?.shutdown()
            tts = null
            return
        }
        ready = true
        next?.invoke()
    }

    private fun whenReady(work: () -> Unit) {
        if (ready) {
            work()
        } else {
            waiting = work
            start()
        }
    }

    private fun speak(language: String, text: String, id: Int, asked: Long) {
        val voice = tts ?: return
        val locale = locales.getOrPut(language) { localeFor(voice, language) } ?: return
        voice.language = locale
        voice.setSpeechRate(RATE)
        // the ride went on while the service was starting: a late announcement is worse than none
        if (id != latest.get() || SystemClock.elapsedRealtime() - asked > TOO_LATE_MS) return
        val volume = Bundle().apply { putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, VOLUME) }
        if (voice.speak(text, TextToSpeech.QUEUE_FLUSH, volume, "announcement") != TextToSpeech.SUCCESS) {
            // the service died: the next announcement starts a new one
            voice.shutdown()
            tts = null
            ready = false
        }
    }

    /** The exact language when the phone has it, else the same language of another country (de-CH -> de-DE). */
    private fun localeFor(voice: TextToSpeech, language: String): Locale? {
        val exact = Locale.forLanguageTag(language)
        if (voice.isLanguageAvailable(exact) >= TextToSpeech.LANG_AVAILABLE) return exact
        return voice.availableLanguages?.firstOrNull { it.language == exact.language }
    }

    private companion object {
        const val RATE = 0.9f
        const val VOLUME = 0.85f
        const val TOO_LATE_MS = 4000L
    }
}
