package app.nagare.downloader.engine

import android.app.DownloadManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.IntentSender
import android.net.Uri
import android.os.StatFs
import app.nagare.downloader.storage.AUDIO
import app.nagare.downloader.storage.CookieStore
import app.nagare.downloader.storage.Publisher
import app.nagare.downloader.storage.mediaUri
import app.nagare.downloader.storage.Remover
import io.flutter.plugin.common.BinaryMessenger
import java.io.File
import java.util.UUID
import java.util.concurrent.ConcurrentHashMap
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/** What the bridge needs from the activity. */
interface EngineHost {
    val appContext: Context
    suspend fun pickDocument(): Uri?
    fun ensureStoragePermission()
    fun view(intent: Intent)

    /** Shows a system confirmation; false if refused or there is no screen. */
    suspend fun confirm(request: IntentSender): Boolean
}

class EngineBridge(private val host: EngineHost, messenger: BinaryMessenger) : EngineHostApi {
    private val context = host.appContext
    private val downloads = Downloads(context, EngineEvents(messenger))
    private val cookies = CookieStore(context)
    private val remover = Remover(host)
    private val probes = ConcurrentHashMap.newKeySet<String>()

    override suspend fun init() = blocking { YtDlp.ensureReady(context) }

    override suspend fun version(): String = blocking {
        YtDlp.ensureReady(context)
        YtDlp.version(context)
    }

    override suspend fun update() = blocking {
        YtDlp.ensureReady(context)
        YtDlp.update(context)
    }

    override suspend fun probe(args: List<String>, url: String): String = blocking {
        val id = "probe-${UUID.randomUUID()}"
        probes += id
        try {
            YtDlp.ensureReady(context)
            check(id in probes) { "Cancelled" }
            YtDlp.run(context, args, url, id)
        } finally {
            probes -= id
        }
    }

    override fun cancelProbe() = probes.toList().forEach {
        probes -= it
        YtDlp.stop(it)
    }

    override fun start(taskId: String, args: List<String>, url: String, audio: Boolean) {
        host.ensureStoragePermission()
        downloads.start(taskId, args, url, audio)
    }

    override fun cancel(taskId: String) = downloads.cancel(taskId)

    override fun discard(taskId: String) = downloads.discard(taskId)

    override fun discardAllExcept(keep: List<String>) = downloads.discardAllExcept(keep)

    override suspend fun importCookies(): Boolean {
        val uri = host.pickDocument() ?: return false
        blocking { cookies.import(uri) }
        return true
    }

    override fun hasCookies() = cookies.exists()

    override fun deleteCookies() = cookies.delete()

    override fun openFile(uri: String) {
        val parsed = mediaUri(uri)
        val intent = Intent(Intent.ACTION_VIEW)
            .setDataAndType(parsed, context.contentResolver.getType(parsed))
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        try {
            host.view(intent)
        } catch (e: ActivityNotFoundException) {
            throw FlutterError("open", "No app can open this file", null)
        }
    }

    override suspend fun deleteFile(uri: String): Boolean = try {
        remover.delete(uri)
    } catch (e: Exception) {
        throw FlutterError("delete", e.message ?: "Cannot delete the file", null)
    }

    override suspend fun missingFiles(uris: List<String>) = remover.missing(uris)

    override fun systemColors(dark: Boolean) = SystemColors.read(context, dark)

    override suspend fun pythonRuntime(): PythonRuntime = blocking {
        YtDlp.ensureReady(context)
        Python.runtime(context)
    }

    override fun copyCookies(): String? = cookies.copyForRun()?.path

    override suspend fun publishFile(path: String): String {
        host.ensureStoragePermission()
        return blocking {
            val file = File(path)
            val audio = file.extension.lowercase() in AUDIO
            Publisher(context).publish(file, audio).first
        }
    }

    override fun freeSpace(path: String): Long = StatFs(path).availableBytes

    override fun showDownloads() {
        try {
            host.view(Intent(DownloadManager.ACTION_VIEW_DOWNLOADS))
        } catch (e: ActivityNotFoundException) {
            throw FlutterError("open", "No app can open this file", null)
        }
    }

    override suspend fun readFile(uri: String): ByteArray = blocking {
        context.contentResolver.openInputStream(mediaUri(uri))!!.use { it.readBytes() }
    }
    /** Runs [block] on a background thread and turns failures into Dart errors. */
    private suspend fun <T> blocking(block: () -> T): T = withContext(Dispatchers.IO) {
        try {
            block()
        } catch (e: Exception) {
            throw FlutterError("engine", YtDlp.errorLine(e), null)
        }
    }
}
