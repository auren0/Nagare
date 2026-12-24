package app.nagare.downloader.playback

import android.content.Context
import app.nagare.downloader.engine.NowPlayingMessage
import app.nagare.downloader.engine.PlaybackEvents
import app.nagare.downloader.engine.PlaybackHostApi
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class PlaybackBridge(context: Context, messenger: BinaryMessenger) : PlaybackHostApi {
    private val events = PlaybackEvents(messenger)
    private val scope = CoroutineScope(Dispatchers.Main.immediate)
    private val session = NowPlayingSession(context) { command, position ->
        scope.launch { runCatching { events.onControl(command, position) } }
    }

    override fun update(now: NowPlayingMessage) = session.update(now)

    override fun clear() = session.clear()
}
