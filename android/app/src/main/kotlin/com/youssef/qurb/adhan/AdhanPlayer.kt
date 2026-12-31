package com.youssef.qurb.adhan

import android.annotation.SuppressLint
import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.PowerManager

/** Plays one recording at a time. [onEnded] runs when it ends by itself or something else takes the sound. */
class AdhanPlayer(private val context: Context, private val onEnded: () -> Unit) {
    private val audio = context.getSystemService(AudioManager::class.java)
    private var player: MediaPlayer? = null

    private val focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
        .setAudioAttributes(ALARM_SOUND)
        .setOnAudioFocusChangeListener { change ->
            // A phone call or another player ends the adhan. For a short sound Android only lowers it.
            if (change == AudioManager.AUDIOFOCUS_LOSS || change == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT) {
                end()
            }
        }
        .build()

    /** False when it could not start: [voice] is not in this build, or a phone call has the sound. */
    fun play(voice: Voice): Boolean {
        stop()
        val recording = recordingOf(context, voice) ?: return false
        if (audio.requestAudioFocus(focus) != AudioManager.AUDIOFOCUS_REQUEST_GRANTED) return false
        val created = MediaPlayer.create(context, recording, ALARM_SOUND, audio.generateAudioSessionId())
        if (created == null) {
            audio.abandonAudioFocusRequest(focus)
            return false
        }
        player = created.apply {
            setWakeMode(context, PowerManager.PARTIAL_WAKE_LOCK)
            setOnCompletionListener { end() }
            setOnErrorListener { _, _, _ ->
                end()
                true
            }
            start()
        }
        return true
    }

    fun stop() {
        player?.release() ?: return
        player = null
        audio.abandonAudioFocusRequest(focus)
    }

    private fun end() {
        stop()
        onEnded()
    }

    companion object {
        /** Android 17 lets an app with exact alarms start only this kind of sound in the background. */
        private val ALARM_SOUND: AudioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ALARM)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build()

        /** The voices whose recordings are in this build. */
        fun availableVoices(context: Context): List<Voice> =
            Voice.entries.filter { recordingOf(context, it) != null }

        @SuppressLint("DiscouragedApi") // The recordings are not in git, so `R.raw` may not have them.
        private fun recordingOf(context: Context, voice: Voice): Int? =
            context.resources.getIdentifier(voice.recording, "raw", context.packageName).takeIf { it != 0 }
    }
}
