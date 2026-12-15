package app.nagare.downloader.background

import android.content.Context
import app.nagare.downloader.engine.BackgroundEvents
import app.nagare.downloader.engine.BackgroundHostApi
import app.nagare.downloader.engine.NoticeMessage
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class BackgroundBridge(
    private val context: Context,
    messenger: BinaryMessenger,
    private val askPermission: () -> Unit,
) : BackgroundHostApi {
    private val events = BackgroundEvents(messenger)
    private val notices = Notices(context)

    init {
        val scope = CoroutineScope(Dispatchers.Main.immediate)
        DownloadService.onTimeLimit = { scope.launch { runCatching { events.onTimeLimit() } } }
    }

    override fun ready() {
        notices.dismissStale()
        Inbox.open(events)
    }

    override fun show(notice: NoticeMessage) = notices.show(notice)

    override fun dismiss(taskId: String) = notices.dismiss(taskId)

    override fun setActive(active: Boolean, text: String, channel: String) {
        if (active) askPermission()
        DownloadService.setActive(context, active, text, channel)
    }
}
