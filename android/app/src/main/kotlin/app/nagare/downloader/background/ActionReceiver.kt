package app.nagare.downloader.background

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Notification buttons that act without opening the app. */
class ActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // Without the app the press waits for its next start; the notice goes now.
        if (!Inbox.offer(intent)) Notices(context).dismissStale()
    }

    companion object {
        const val ACTION = "app.nagare.downloader.TASK_ACTION"
        const val TASK = "task"
        const val ACTION_NAME = "action"
    }
}
