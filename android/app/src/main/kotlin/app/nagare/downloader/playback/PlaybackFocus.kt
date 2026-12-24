package app.nagare.downloader.playback

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Build
import android.os.PowerManager
import app.nagare.downloader.engine.PlaybackCommandMessage

/**
 * Audio focus, unplugged headphones and the wake lock: what a player owes the
 * rest of the phone.
 */
class PlaybackFocus(
    private val context: Context,
    private val send: (PlaybackCommandMessage) -> Unit,
) {
    private val manager = context.getSystemService(AudioManager::class.java)
    private val wakeLock = context.getSystemService(PowerManager::class.java)
        .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "nagare:playback")
        .apply { setReferenceCounted(false) }

    private var playing = false
    private var focused = false

    /** Paused by a call or the like; play again when it is over. */
    private var interrupted = false
    private var listening = false

    private val listener = AudioManager.OnAudioFocusChangeListener { change ->
        when (change) {
            AudioManager.AUDIOFOCUS_LOSS -> {
                focused = false
                interrupted = false
                send(PlaybackCommandMessage.PAUSE)
            }
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                interrupted = playing
                send(PlaybackCommandMessage.PAUSE)
            }
            AudioManager.AUDIOFOCUS_GAIN -> if (interrupted) {
                interrupted = false
                send(PlaybackCommandMessage.PLAY)
            }
        }
    }

    private val request = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build(),
            )
            .setOnAudioFocusChangeListener(listener)
            .build()
    } else {
        null
    }

    private val noisy = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            send(PlaybackCommandMessage.PAUSE)
        }
    }

    fun setPlaying(value: Boolean) {
        val started = value && !playing
        playing = value
        if (!value) {
            quiet()
            return
        }
        interrupted = false
        if (started && !focused) {
            focused = requestFocus()
            if (!focused) send(PlaybackCommandMessage.PAUSE)
        }
        // Long enough for any file; released on pause.
        if (started) wakeLock.acquire(12 * 60 * 60 * 1000L)
        if (!listening) {
            val filter = IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY)
            context.registerReceiver(noisy, filter)
            listening = true
        }
    }

    fun release() {
        playing = false
        interrupted = false
        quiet()
        if (!focused) return
        focused = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.abandonAudioFocusRequest(request!!)
        } else {
            @Suppress("DEPRECATION")
            manager.abandonAudioFocus(listener)
        }
    }

    private fun quiet() {
        if (wakeLock.isHeld) wakeLock.release()
        if (listening) {
            context.unregisterReceiver(noisy)
            listening = false
        }
    }

    private fun requestFocus(): Boolean {
        val result = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.requestAudioFocus(request!!)
        } else {
            @Suppress("DEPRECATION")
            manager.requestAudioFocus(listener, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN)
        }
        return result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }
}
