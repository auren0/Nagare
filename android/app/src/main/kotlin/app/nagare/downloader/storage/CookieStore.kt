package app.nagare.downloader.storage

import android.content.Context
import android.net.Uri
import java.io.File

/**
 * Netscape cookies.txt in app-private storage that is excluded from backup.
 * Cookies are secrets: never log their content.
 */
class CookieStore(private val context: Context) {
    private val file = File(context.noBackupFilesDir, "cookies.txt")
    private val runs = File(context.noBackupFilesDir, "cookie-runs")

    fun exists() = file.exists()

    fun delete() {
        file.delete()
    }

    fun import(uri: Uri) {
        val bytes = context.contentResolver.openInputStream(uri)?.use { input ->
            input.readNBytesCompat(MAX_SIZE + 1)
        } ?: error("Cannot read the file")
        require(bytes.size <= MAX_SIZE) { "The file is too large" }
        val text = bytes.decodeToString()
        require(HEADER.containsMatchIn(text.substringBefore('\n'))) {
            "Not a Netscape cookies.txt file"
        }
        file.writeText(text)
    }

    /**
     * yt-dlp rewrites the cookie file when it exits, so each run gets its own copy
     * and parallel downloads cannot corrupt the original.
     */
    fun copyForRun(): File? {
        if (!file.exists()) return null
        runs.mkdirs()
        return file.copyTo(File.createTempFile("run", ".txt", runs), overwrite = true)
    }

    fun clearRunCopies() {
        runs.deleteRecursively()
    }

    private fun java.io.InputStream.readNBytesCompat(limit: Int): ByteArray {
        val out = java.io.ByteArrayOutputStream()
        val buffer = ByteArray(8192)
        while (out.size() < limit) {
            val count = read(buffer)
            if (count < 0) break
            out.write(buffer, 0, count)
        }
        return out.toByteArray()
    }

    private companion object {
        const val MAX_SIZE = 5 * 1024 * 1024
        val HEADER = Regex("^﻿?#( Netscape)? HTTP Cookie File")
    }
}
