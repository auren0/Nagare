package app.nagare.downloader

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import app.nagare.downloader.background.BackgroundBridge
import app.nagare.downloader.engine.BackgroundHostApi
import app.nagare.downloader.engine.EngineBridge
import app.nagare.downloader.engine.EngineHost
import app.nagare.downloader.engine.EngineHostApi
import app.nagare.downloader.engine.PlaybackHostApi
import app.nagare.downloader.engine.ScreenHostApi
import app.nagare.downloader.playback.PlaybackBridge
import app.nagare.downloader.playback.ScreenBridge
import io.flutter.embedding.engine.FlutterEngine

/**
 * The one Flutter engine of the process. It outlives the activity, so the Dart
 * queue keeps running while the foreground service holds the process.
 */
object AppEngine {
    private var engine: FlutterEngine? = null

    /** The activity on screen, for what only an activity can do. */
    var activity: MainActivity? = null

    lateinit var screen: ScreenBridge
        private set

    fun obtain(context: Context): FlutterEngine = engine ?: create(context.applicationContext)

    private fun create(context: Context): FlutterEngine {
        val created = FlutterEngine(context)
        val messenger = created.dartExecutor.binaryMessenger
        val host = Host(context)
        EngineHostApi.setUp(messenger, EngineBridge(host, messenger))
        PlaybackHostApi.setUp(messenger, PlaybackBridge(context, messenger))
        screen = ScreenBridge(context, messenger) { activity }
        ScreenHostApi.setUp(messenger, screen)
        BackgroundHostApi.setUp(
            messenger,
            BackgroundBridge(context, messenger) { host.askNotifications() },
        )
        engine = created
        return created
    }

    private class Host(override val appContext: Context) : EngineHost {
        private var askedNotifications = false

        override suspend fun pickDocument(): Uri? = activity?.pickDocument()

        override fun ensureStoragePermission() {
            // Android 10+ publishes through MediaStore and needs no permission.
            if (Build.VERSION.SDK_INT > Build.VERSION_CODES.P) return
            ask(Manifest.permission.WRITE_EXTERNAL_STORAGE)
        }

        /** Once per process: the system stops showing the dialog after two refusals. */
        fun askNotifications() {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU || askedNotifications) return
            askedNotifications = ask(Manifest.permission.POST_NOTIFICATIONS)
        }

        /** False if there is no activity to ask from. */
        private fun ask(permission: String): Boolean {
            val screen = activity ?: return false
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                screen.checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED
            ) {
                screen.requestPermissions(arrayOf(permission), permission.hashCode() and 0xffff)
            }
            return true
        }

        override suspend fun confirm(request: IntentSender): Boolean =
            activity?.confirm(request) ?: false

        override fun view(intent: Intent) {
            val screen = activity
            if (screen != null) {
                screen.startActivity(intent)
            } else {
                appContext.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            }
        }
    }
}
