package app.nagare.downloader

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import app.nagare.downloader.engine.EngineBridge
import app.nagare.downloader.engine.EngineHost
import app.nagare.downloader.engine.EngineHostApi
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.CompletableDeferred

class MainActivity : FlutterActivity(), EngineHost {
    private var bridge: EngineBridge? = null
    private var picked: CompletableDeferred<Uri?>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        bridge = EngineBridge(this, messenger).also { EngineHostApi.setUp(messenger, it) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        EngineHostApi.setUp(flutterEngine.dartExecutor.binaryMessenger, null)
        bridge?.dispose()
        bridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override val appContext: Context get() = applicationContext

    override suspend fun pickDocument(): Uri? {
        picked?.complete(null)
        val result = CompletableDeferred<Uri?>().also { picked = it }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        startActivityForResult(intent, PICK_REQUEST)
        return result.await()
    }

    @Deprecated("FlutterActivity is not a ComponentActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_REQUEST) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        picked?.complete(data?.data?.takeIf { resultCode == Activity.RESULT_OK })
        picked = null
    }

    override fun ensureStoragePermission() {
        // Android 10+ publishes through MediaStore and needs no permission.
        if (Build.VERSION.SDK_INT !in Build.VERSION_CODES.M..Build.VERSION_CODES.P) return
        val permission = Manifest.permission.WRITE_EXTERNAL_STORAGE
        if (checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED) {
            requestPermissions(arrayOf(permission), PERMISSION_REQUEST)
        }
    }

    override fun view(intent: Intent) = startActivity(intent)

    private companion object {
        const val PICK_REQUEST = 1001
        const val PERMISSION_REQUEST = 1002
    }
}
