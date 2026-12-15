package app.nagare.downloader.engine

import android.content.Context
import android.util.Log
import app.nagare.downloader.storage.Publisher
import java.io.File
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** Running downloads. The Dart queue decides how many. Call from the main thread only. */
class Downloads(private val context: Context, private val events: EngineEvents) {
    private class Run(val processId: String, val dir: File) {
        lateinit var job: Job
    }

    private val scope = CoroutineScope(Dispatchers.Main)
    private val runs = HashMap<String, Run>()
    private var sequence = 0

    fun start(taskId: String, args: List<String>, url: String, audio: Boolean) {
        cancel(taskId)
        // Unique per run, so a resumed task cannot collide with its dying predecessor.
        val run = Run("$taskId#${sequence++}", workDir(taskId))
        runs[taskId] = run
        run.job = scope.launch {
            try {
                download(taskId, run, args, url, audio)
            } catch (e: CancellationException) {
                throw e
            } catch (e: Exception) {
                // A cancelled run ends with an error from the killed process.
                if (run.job.isActive) {
                    runs.remove(taskId)
                    val message = YtDlp.errorLine(e)
                    Log.e(TAG, message)
                    events.onFailed(taskId, message)
                }
            }
        }
    }

    private suspend fun download(
        taskId: String,
        run: Run,
        args: List<String>,
        url: String,
        audio: Boolean,
    ) {
        events.onStarted(taskId)
        var file: String? = null
        val (uri, size) = withContext(Dispatchers.IO) {
            YtDlp.ensureReady(context)
            run.dir.mkdirs()
            // --no-quiet keeps progress on stdout, where the wrapper reads it.
            val command = args + listOf(
                "-P", run.dir.path,
                "--print", "after_move:$DONE%(filepath)s",
                "--no-quiet",
            )
            if (!run.job.isActive) throw CancellationException()
            YtDlp.run(context, command, url, run.processId) { line ->
                when {
                    // Cancelled before the process was registered.
                    !run.job.isActive -> YtDlp.kill(run.processId, run.dir)
                    line.startsWith(DONE) -> file = line.removePrefix(DONE)
                    line.startsWith(PREFIX) -> scope.launch {
                        if (run.job.isActive) events.onOutput(taskId, line)
                    }
                }
            }
            val path = file ?: error("yt-dlp did not report an output file")
            Publisher(context).publish(File(path), audio).also { run.dir.deleteRecursively() }
        }
        runs.remove(taskId)
        events.onDone(taskId, uri, size)
    }

    fun cancel(taskId: String) {
        val run = runs.remove(taskId) ?: return
        run.job.cancel()
        YtDlp.kill(run.processId, run.dir)
    }

    fun discard(taskId: String) {
        cancel(taskId)
        delete(listOf(workDir(taskId)))
    }

    fun discardAllExcept(keep: List<String>) {
        val dirs = YtDlp.workRoot(context).listFiles().orEmpty()
        delete(dirs.filter { it.name !in keep && it.name !in runs })
    }

    private fun delete(dirs: List<File>) {
        scope.launch(Dispatchers.IO) { dirs.forEach { it.deleteRecursively() } }
    }

    private fun workDir(taskId: String) = File(YtDlp.workRoot(context), taskId)

    private companion object {
        const val PREFIX = "NGR|"
        const val DONE = "NGR|D|"
    }
}
