package app.nagare.downloader

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.content.res.Configuration
import android.net.Uri
import android.os.Bundle
import androidx.lifecycle.Lifecycle
import app.nagare.downloader.background.Inbox
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.CompletableDeferred

class MainActivity : FlutterActivity() {
    private var picked: CompletableDeferred<Uri?>? = null

    override fun provideFlutterEngine(context: Context): FlutterEngine = AppEngine.obtain(context)

    /** Plugins were registered when the engine was made. */
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) = Unit

    override fun shouldDestroyEngineWithHost() = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        AppEngine.activity = this
        // A recreated or reopened-from-recents activity carries an old intent.
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !fromHistory) Inbox.offer(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        Inbox.offer(intent)
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        AppEngine.screen.onUserLeave()
    }

    override fun onPictureInPictureModeChanged(inPip: Boolean, config: Configuration) {
        super.onPictureInPictureModeChanged(inPip, config)
        // Closing the small window stops the activity first; expanding it does not.
        val closed = !inPip && lifecycle.currentState == Lifecycle.State.CREATED
        AppEngine.screen.onPipChanged(inPip, closed)
    }

    override fun onDestroy() {
        picked?.complete(null)
        if (AppEngine.activity === this) AppEngine.activity = null
        super.onDestroy()
    }

    suspend fun pickDocument(): Uri? {
        picked?.complete(null)
        val result = CompletableDeferred<Uri?>().also { picked = it }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        startActivityForResult(intent, PICK_REQUEST)
        return result.await()
    }

    private var confirmed: CompletableDeferred<Boolean>? = null

    /** A system dialog, for example "Allow Nagare to delete this file?". */
    suspend fun confirm(request: IntentSender): Boolean {
        confirmed?.complete(false)
        val result = CompletableDeferred<Boolean>().also { confirmed = it }
        startIntentSenderForResult(request, CONFIRM_REQUEST, null, 0, 0, 0)
        return result.await()
    }

    @Deprecated("FlutterActivity is not a ComponentActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == CONFIRM_REQUEST) {
            confirmed?.complete(resultCode == Activity.RESULT_OK)
            confirmed = null
            return
        }
        if (requestCode != PICK_REQUEST) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        picked?.complete(data?.data?.takeIf { resultCode == Activity.RESULT_OK })
        picked = null
    }

    private companion object {
        const val PICK_REQUEST = 1001
        const val CONFIRM_REQUEST = 1002
    }
}
