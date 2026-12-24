package app.nagare.downloader.engine

import android.content.Context
import java.io.File

/**
 * Where youtubedl-android unpacked its Python, set up the way the wrapper runs
 * yt-dlp. Dart uses it to start gallery-dl. Call after [YtDlp.ensureReady].
 */
object Python {
    fun runtime(context: Context): PythonRuntime {
        val home = File(context.noBackupFilesDir, "youtubedl-android/packages/python/usr")
        val binary = File(context.applicationInfo.nativeLibraryDir, "libpython.so")
        check(binary.exists() && home.isDirectory) { "Python is not unpacked" }
        return PythonRuntime(
            python = binary.path,
            environment = mapOf(
                "LD_LIBRARY_PATH" to "${home.path}/lib",
                "SSL_CERT_FILE" to "${home.path}/etc/tls/cert.pem",
                "PYTHONHOME" to home.path,
                "HOME" to home.path,
                "TMPDIR" to context.cacheDir.path,
            ),
            workRoot = YtDlp.workRoot(context).path,
        )
    }
}
