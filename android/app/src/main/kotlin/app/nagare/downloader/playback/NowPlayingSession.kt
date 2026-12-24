package app.nagare.downloader.playback

import android.content.Context
import android.graphics.Bitmap
import android.graphics.drawable.Icon
import android.media.MediaMetadata
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import app.nagare.downloader.R
import app.nagare.downloader.engine.NowPlayingMessage
import app.nagare.downloader.engine.PlaybackCommandMessage

/**
 * The MediaSession: what the lock screen, headsets and the system's media
 * controls see. Call from the main thread.
 */
class NowPlayingSession(
    private val context: Context,
    val command: (PlaybackCommandMessage, Long) -> Unit,
) {
    private var session: MediaSession? = null
    private val focus = PlaybackFocus(context) { command(it, 0) }
    private val main = Handler(Looper.getMainLooper())

    var now: NowPlayingMessage? = null
        private set
    var artwork: Bitmap? = null
        private set
    private var artworkUrl: String? = null

    val token: MediaSession.Token? get() = session?.sessionToken

    fun update(message: NowPlayingMessage) {
        now = message
        if (session == null) session = create()
        if (message.artworkUrl != artworkUrl) loadArtwork(message.artworkUrl)
        publish()
        PlaybackService.show(context, this)
        focus.setPlaying(message.playing)
    }

    fun clear() {
        focus.release()
        PlaybackService.stop()
        session?.release()
        session = null
        now = null
        artwork = null
        artworkUrl = null
    }

    private fun create() = MediaSession(context, "Nagare").apply {
        setCallback(object : MediaSession.Callback() {
            override fun onPlay() = command(PlaybackCommandMessage.PLAY, 0)
            override fun onPause() = command(PlaybackCommandMessage.PAUSE, 0)
            override fun onStop() = command(PlaybackCommandMessage.STOP, 0)
            override fun onSeekTo(pos: Long) = command(PlaybackCommandMessage.SEEK, pos)
            override fun onRewind() = command(PlaybackCommandMessage.REWIND, 0)
            override fun onFastForward() = command(PlaybackCommandMessage.FORWARD, 0)
            override fun onCustomAction(action: String, extras: android.os.Bundle?) {
                when (action) {
                    BACK -> onRewind()
                    FORWARD -> onFastForward()
                }
            }
        })
        isActive = true
    }

    private fun publish() {
        val message = now ?: return
        val session = session ?: return
        session.setMetadata(
            MediaMetadata.Builder()
                .putString(MediaMetadata.METADATA_KEY_TITLE, message.title)
                .putString(MediaMetadata.METADATA_KEY_ARTIST, message.artist)
                .putLong(MediaMetadata.METADATA_KEY_DURATION, message.durationMs)
                .putBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART, artwork)
                .build(),
        )
        val state = if (message.playing) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED
        session.setPlaybackState(
            PlaybackState.Builder()
                .setState(
                    state,
                    message.positionMs,
                    if (message.playing) message.speed.toFloat() else 0f,
                    SystemClock.elapsedRealtime(),
                )
                .setActions(
                    PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or
                        PlaybackState.ACTION_PLAY_PAUSE or PlaybackState.ACTION_STOP or
                        PlaybackState.ACTION_SEEK_TO or PlaybackState.ACTION_REWIND or
                        PlaybackState.ACTION_FAST_FORWARD,
                )
                // Android 13+ builds its buttons from these, not from the notification.
                .addCustomAction(custom(BACK, message.backLabel, R.drawable.ic_media_skip_back_10))
                .addCustomAction(
                    custom(FORWARD, message.forwardLabel, R.drawable.ic_media_skip_forward_10),
                )
                .build(),
        )
    }

    private fun custom(action: String, label: String, icon: Int) =
        PlaybackState.CustomAction.Builder(action, label, icon).build()

    /** The thumbnail of the source; without network there is just no picture. */
    private fun loadArtwork(url: String?) {
        artworkUrl = url
        artwork = null
        if (url == null) return
        Artwork.load(url) { bitmap ->
            main.post {
                if (url != artworkUrl || bitmap == null) return@post
                artwork = bitmap
                publish()
                PlaybackService.refresh(context)
            }
        }
    }

    companion object {
        const val BACK = "back"
        const val FORWARD = "forward"

        fun icon(context: Context, resource: Int): Icon = Icon.createWithResource(context, resource)
    }
}
