package app.nagare.downloader.background

import android.content.Intent
import app.nagare.downloader.engine.BackgroundEvents
import app.nagare.downloader.engine.NoticeActionMessage
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

/** Shares and button presses, held until the Dart side listens. Main thread only. */
object Inbox {
    private val scope = CoroutineScope(Dispatchers.Main.immediate)
    private var events: BackgroundEvents? = null
    private val waiting = mutableListOf<suspend (BackgroundEvents) -> Unit>()

    fun open(target: BackgroundEvents) {
        events = target
        waiting.forEach { deliver(it, target) }
        waiting.clear()
    }

    private fun deliver(send: suspend (BackgroundEvents) -> Unit, target: BackgroundEvents) {
        // Dart may be gone by now; there is nobody to tell.
        scope.launch { runCatching { send(target) } }
    }

    /** True if the intent was a share or a task action and the app is listening. */
    fun offer(intent: Intent): Boolean {
        val send: suspend (BackgroundEvents) -> Unit = when (intent.action) {
            Intent.ACTION_SEND -> {
                val text = intent.getStringExtra(Intent.EXTRA_TEXT) ?: return false
                { it.onShared(text) }
            }
            ActionReceiver.ACTION -> {
                val task = intent.getStringExtra(ActionReceiver.TASK) ?: return false
                val name = intent.getStringExtra(ActionReceiver.ACTION_NAME)
                val action = NoticeActionMessage.entries.find { it.name == name } ?: return false
                { it.onAction(task, action) }
            }
            else -> return false
        }
        val target = events
        if (target == null) waiting.add(send) else deliver(send, target)
        return target != null
    }
}
