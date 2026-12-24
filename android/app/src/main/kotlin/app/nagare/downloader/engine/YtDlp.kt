package app.nagare.downloader.engine

import android.content.Context
import android.util.Log
import app.nagare.downloader.storage.CookieStore
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import java.io.File

const val TAG = "Nagare"

/** Process-wide access to yt-dlp. All calls block; run them off the main thread. */
object YtDlp {
    private var ready = false
    private val dl get() = YoutubeDL.getInstance()

    fun workRoot(context: Context) = File(context.noBackupFilesDir, "work")

    @Synchronized
    fun ensureReady(context: Context) {
        if (ready) return
        dl.init(context)
        FFmpeg.getInstance().init(context)
        CookieStore(context).clearRunCopies()
        // Null means the bundled, outdated yt-dlp. Offline: it is retried on the next start.
        if (dl.version(context) == null) {
            runCatching { update(context) }.onFailure { Log.w(TAG, "update: ${errorLine(it)}") }
        }
        ready = true
    }

    fun version(context: Context): String = dl.version(context) ?: "bundled"

    fun update(context: Context) {
        dl.updateYoutubeDL(context, YoutubeDL.UpdateChannel.STABLE)
    }

    /** [args] are options only; [url] always goes after `--`. */
    fun run(
        context: Context,
        args: List<String>,
        url: String,
        processId: String? = null,
        onLine: ((String) -> Unit)? = null,
    ): String {
        val cookies = CookieStore(context).copyForRun()
        try {
            val command = args.toMutableList()
            command += listOf("--cache-dir", File(context.cacheDir, "yt-dlp").path)
            if (cookies != null) command += listOf("--cookies", cookies.path)
            command += listOf("--", url)
            val request = YoutubeDLRequest(emptyList<String>()).addCommands(command)
            val callback: ((Float, Long, String) -> Unit)? =
                onLine?.let { sink -> { _, _, line -> sink(line) } }
            return dl.execute(request, processId, false, callback).out
        } finally {
            cookies?.delete()
        }
    }

    /** Kills a run that has no work dir, such as a probe. */
    fun stop(processId: String) {
        dl.destroyProcessById(processId)
    }

    /**
     * The wrapper's own kill misses child processes such as ffmpeg, so also kill
     * every process of ours that has [dir] on its command line.
     */
    fun kill(processId: String, dir: File) {
        dl.destroyProcessById(processId)
        File("/proc").listFiles()?.forEach { entry ->
            val pid = entry.name.toIntOrNull() ?: return@forEach
            if (pid == android.os.Process.myPid()) return@forEach
            val command = runCatching { File(entry, "cmdline").readText() }.getOrNull()
                ?: return@forEach
            if ("${dir.path}/" in command || "${dir.path}\u0000" in command) {
                android.os.Process.killProcess(pid)
            }
        }
    }

    /** The `ERROR:` line of yt-dlp output, without warnings and tracebacks. */
    fun errorLine(error: Throwable): String {
        val lines = error.message.orEmpty().lines().filter { it.isNotBlank() }
        val start = lines.indexOfLast { it.startsWith("ERROR:") }
        // Some errors put the text on the lines after the prefix.
        val text = lines.drop(maxOf(start, 0)).joinToString(" ") { it.trim() }
            .removePrefix("ERROR:").trim()
        return text.ifEmpty { error.javaClass.simpleName }
    }
}
