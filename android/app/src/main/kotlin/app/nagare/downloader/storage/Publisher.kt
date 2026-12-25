package app.nagare.downloader.storage

import android.content.ContentValues
import android.content.Context
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.webkit.MimeTypeMap
import java.io.File
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * A published picture's location ends in `#.gif` or the like, because Dart tells
 * pictures by extension and a content URI has none. This drops it again.
 */
fun mediaUri(location: String): Uri = Uri.parse(location.substringBefore('#'))

// The same lists as in lib/core/models/media.dart.
private val IMAGES = setOf("jpg", "jpeg", "png", "gif", "webp", "bmp")
private val VIDEOS = setOf(
    "mp4", "m4v", "mkv", "webm", "mov", "avi", "flv", "ts", "wmv", "3gp", "ogv",
)
val AUDIO = setOf("mp3", "m4a", "aac", "ogg", "oga", "opus", "wav", "flac", "wma")

/** Copies a finished file into Movies, Music, Pictures or Download, each under Nagare. */
class Publisher(private val context: Context) {
    /** Returns the content URI and the size. Blocks. */
    fun publish(file: File, audio: Boolean): Pair<String, Long> {
        val size = file.length()
        // A picture or GIF can come from yt-dlp too, so the file decides.
        val extension = file.extension.lowercase()
        val image = extension in IMAGES
        val folder = when {
            image -> Environment.DIRECTORY_PICTURES
            audio -> Environment.DIRECTORY_MUSIC
            extension in VIDEOS -> Environment.DIRECTORY_MOVIES
            else -> Environment.DIRECTORY_DOWNLOADS
        }
        val uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            insert(file, audio, "$folder/Nagare")
        } else {
            copyAndScan(file, audio, folder)
        }
        val mark = if (image && uri.startsWith("content:")) "#.${file.extension.lowercase()}" else ""
        return uri + mark to size
    }

    private fun insert(file: File, audio: Boolean, path: String): String {
        val volume = MediaStore.VOLUME_EXTERNAL_PRIMARY
        val collection = when {
            path.startsWith(Environment.DIRECTORY_PICTURES) ->
                MediaStore.Images.Media.getContentUri(volume)
            // Only asked for on Android 10 and later, where it exists.
            path.startsWith(Environment.DIRECTORY_DOWNLOADS) &&
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ->
                MediaStore.Downloads.getContentUri(volume)
            audio -> MediaStore.Audio.Media.getContentUri(volume)
            else -> MediaStore.Video.Media.getContentUri(volume)
        }
        val resolver = context.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, file.name)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType(file, audio))
            put(MediaStore.MediaColumns.RELATIVE_PATH, path)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = resolver.insert(collection, values) ?: error("Cannot create the media file")
        try {
            resolver.openOutputStream(uri)!!.use { out -> file.inputStream().use { it.copyTo(out) } }
            val done = ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }
            resolver.update(uri, done, null, null)
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
        return uri.toString()
    }

    /** Android 9 and older: a plain public file, then the media scanner. */
    private fun copyAndScan(file: File, audio: Boolean, folder: String): String {
        @Suppress("DEPRECATION")
        val dir = File(Environment.getExternalStoragePublicDirectory(folder), "Nagare")
        dir.mkdirs()
        var target = File(dir, file.name)
        var number = 1
        while (target.exists()) {
            target = File(dir, "${file.nameWithoutExtension} (${number++}).${file.extension}")
        }
        file.copyTo(target)
        var uri: String? = null
        val scanned = CountDownLatch(1)
        MediaScannerConnection.scanFile(
            context, arrayOf(target.path), arrayOf(mimeType(file, audio)),
        ) { _, result ->
            uri = result?.toString()
            scanned.countDown()
        }
        scanned.await(10, TimeUnit.SECONDS)
        return uri ?: target.path
    }

    private fun mimeType(file: File, audio: Boolean): String {
        val extension = file.extension.lowercase()
        if (audio && extension !in IMAGES) {
            return when (extension) {
                "m4a", "mp4", "aac" -> "audio/mp4"
                "mp3" -> "audio/mpeg"
                "opus", "ogg" -> "audio/ogg"
                "webm" -> "audio/webm"
                else -> "audio/*"
            }
        }
        val known = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension)
        if (known != null) return known
        if (extension == "apk") return "application/vnd.android.package-archive"
        // Anything else keeps its name as it is.
        return if (extension in VIDEOS) "video/*" else "application/octet-stream"
    }
}
