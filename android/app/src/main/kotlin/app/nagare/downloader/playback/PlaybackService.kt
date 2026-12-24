package app.nagare.downloader.playback

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Log
import app.nagare.downloader.MainActivity
import app.nagare.downloader.R
import app.nagare.downloader.engine.PlaybackCommandMessage
import app.nagare.downloader.engine.TAG

/** Holds the process while a file is open in the player, with its notification. */
class PlaybackService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        instance = this
        val session = current
        // A foreground start must be answered even if the file was closed meanwhile.
        val notification = session?.let { notification(this, it) } ?: empty(this)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
            } else {
                startForeground(ID, notification)
            }
        } catch (e: IllegalStateException) {
            Log.w(TAG, "playback service: ${e.message}")
            stopSelf()
            return START_NOT_STICKY
        }
        if (session?.now == null) {
            stopSelf()
        } else {
            when (intent?.action) {
                PLAY -> session.command(PlaybackCommandMessage.PLAY, 0)
                PAUSE -> session.command(PlaybackCommandMessage.PAUSE, 0)
                NowPlayingSession.BACK -> session.command(PlaybackCommandMessage.REWIND, 0)
                NowPlayingSession.FORWARD -> session.command(PlaybackCommandMessage.FORWARD, 0)
            }
        }
        return START_NOT_STICKY
    }

    /** Swiped from recents: what plays goes on, what is paused is closed. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        val session = current ?: return
        if (session.now?.playing != true) session.command(PlaybackCommandMessage.STOP, 0)
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        super.onDestroy()
    }

    companion object {
        private const val ID = 2
        private const val CHANNEL = "playback"
        private const val PLAY = "play"
        private const val PAUSE = "pause"

        private var instance: PlaybackService? = null
        private var current: NowPlayingSession? = null

        fun show(context: Context, session: NowPlayingSession) {
            current = session
            val manager = context.getSystemService(NotificationManager::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                manager.createNotificationChannel(
                    NotificationChannel(CHANNEL, session.now?.channel, NotificationManager.IMPORTANCE_LOW),
                )
            }
            if (instance != null) {
                refresh(context)
                return
            }
            val intent = Intent(context, PlaybackService::class.java)
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } catch (e: IllegalStateException) {
                Log.w(TAG, "playback service: ${e.message}")
            }
        }

        fun refresh(context: Context) {
            val session = current ?: return
            if (instance == null || session.now == null) return
            context.getSystemService(NotificationManager::class.java)
                .notify(ID, notification(context, session))
        }

        fun stop() {
            current = null
            instance?.stopSelf()
            instance = null
        }

        @Suppress("DEPRECATION")
        private fun builder(context: Context) = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL)
        } else {
            Notification.Builder(context)
        }.setSmallIcon(R.drawable.ic_notification)

        private fun empty(context: Context) = builder(context).build()

        private fun notification(context: Context, session: NowPlayingSession): Notification {
            val now = session.now ?: return empty(context)
            val open = PendingIntent.getActivity(
                context,
                0,
                Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
                PendingIntent.FLAG_IMMUTABLE,
            )
            fun button(action: String, label: String, icon: Int) = Notification.Action.Builder(
                NowPlayingSession.icon(context, icon),
                label,
                PendingIntent.getService(
                    context,
                    0,
                    Intent(context, PlaybackService::class.java).setAction(action),
                    PendingIntent.FLAG_IMMUTABLE,
                ),
            ).build()
            val toggle = if (now.playing) {
                button(PAUSE, now.pauseLabel, R.drawable.ic_media_pause)
            } else {
                button(PLAY, now.playLabel, R.drawable.ic_media_play)
            }
            return builder(context)
                .setContentTitle(now.title)
                .setContentText(now.artist)
                .setLargeIcon(session.artwork)
                .setContentIntent(open)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .setOnlyAlertOnce(true)
                .setOngoing(now.playing)
                .setShowWhen(false)
                .addAction(
                    button(
                        NowPlayingSession.BACK,
                        now.backLabel,
                        R.drawable.ic_media_skip_back_10,
                    ),
                )
                .addAction(toggle)
                .addAction(
                    button(
                        NowPlayingSession.FORWARD,
                        now.forwardLabel,
                        R.drawable.ic_media_skip_forward_10,
                    ),
                )
                .setStyle(
                    Notification.MediaStyle()
                        .setMediaSession(session.token)
                        .setShowActionsInCompactView(0, 1, 2),
                )
                .build()
        }
    }
}
