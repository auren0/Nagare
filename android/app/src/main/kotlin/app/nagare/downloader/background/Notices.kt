package app.nagare.downloader.background

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import app.nagare.downloader.MainActivity
import app.nagare.downloader.R
import app.nagare.downloader.engine.NoticeActionMessage
import app.nagare.downloader.engine.NoticeKindMessage
import app.nagare.downloader.engine.NoticeMessage
import app.nagare.downloader.storage.mediaUri

/** Task notifications and the summary shown by the foreground service. */
class Notices(private val context: Context) {
    private val manager = context.getSystemService(NotificationManager::class.java)

    fun show(notice: NoticeMessage) {
        val running = notice.kind == NoticeKindMessage.PROGRESS
        val loud = notice.kind == NoticeKindMessage.DONE || notice.kind == NoticeKindMessage.FAILED
        val builder = if (loud) {
            builder(RESULTS, notice.channel, NotificationManager.IMPORTANCE_DEFAULT)
        } else {
            builder(PROGRESS, notice.channel, NotificationManager.IMPORTANCE_LOW)
        }
        builder
            .setContentTitle(notice.title)
            .setContentText(notice.text)
            .setContentIntent(tap(notice))
            .setOnlyAlertOnce(true)
            .setOngoing(running)
            .setAutoCancel(!running)
        if (running) {
            val percent = notice.percent?.toInt()
            builder.setGroup(GROUP).setProgress(100, percent ?: 0, percent == null)
        }
        for (button in notice.buttons) {
            val intent = action(notice.taskId, button.action)
            builder.addAction(Notification.Action.Builder(null, button.label, intent).build())
        }
        manager.notify(notice.taskId, if (running) ID_PROGRESS else ID_RESULT, builder.build())
    }

    fun dismiss(taskId: String) {
        manager.cancel(taskId, ID_PROGRESS)
        manager.cancel(taskId, ID_RESULT)
    }

    /** Progress notices outlive the process that posted them. */
    fun dismissStale() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return
        manager.activeNotifications
            .filter { it.id == ID_PROGRESS && it.tag != null }
            .forEach { manager.cancel(it.tag, it.id) }
    }

    fun summary(text: String, channel: String): Notification =
        builder(PROGRESS, channel, NotificationManager.IMPORTANCE_LOW)
            .setContentTitle("Nagare")
            .setContentText(text)
            .setContentIntent(open())
            .setOngoing(true)
            .setGroup(GROUP)
            .setGroupSummary(true)
            .build()

    private fun builder(id: String, name: String, importance: Int): Notification.Builder {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            if (name.isNotEmpty()) {
                // Creating it again only updates the translated name.
                manager.createNotificationChannel(NotificationChannel(id, name, importance))
            }
            Notification.Builder(context, id)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        return builder.setSmallIcon(R.drawable.ic_notification)
    }

    private fun tap(notice: NoticeMessage): PendingIntent {
        val path = notice.path
        if (notice.kind != NoticeKindMessage.DONE || path?.startsWith("content:") != true) {
            return open()
        }
        val uri = mediaUri(path)
        val view = Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, context.contentResolver.getType(uri))
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        return PendingIntent.getActivity(context, path.hashCode(), view, FLAGS)
    }

    private fun open(): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return PendingIntent.getActivity(context, 0, intent, FLAGS)
    }

    /**
     * Pause and cancel work in place. Resume and retry open the app, because
     * the process may be gone and the service may only start from the front.
     */
    private fun action(taskId: String, action: NoticeActionMessage): PendingIntent {
        val opens = action == NoticeActionMessage.RESUME || action == NoticeActionMessage.RETRY
        val target = if (opens) MainActivity::class.java else ActionReceiver::class.java
        val intent = Intent(context, target)
            .setAction(ActionReceiver.ACTION)
            // Extras do not make intents different, data does.
            .setData(Uri.fromParts("task", taskId, action.name))
            .putExtra(ActionReceiver.TASK, taskId)
            .putExtra(ActionReceiver.ACTION_NAME, action.name)
        return if (opens) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            PendingIntent.getActivity(context, 0, intent, FLAGS)
        } else {
            PendingIntent.getBroadcast(context, 0, intent, FLAGS)
        }
    }

    private companion object {
        const val PROGRESS = "progress"
        const val RESULTS = "results"
        const val GROUP = "downloads"
        const val ID_PROGRESS = 1
        const val ID_RESULT = 2
        const val FLAGS = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    }
}
