package app.nagare.downloader.playback

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

/** Fetches a thumbnail, small enough for a notification. */
object Artwork {
    private const val MAX_SIDE = 640
    private const val MAX_BYTES = 8 * 1024 * 1024

    /** [done] is called on a background thread. */
    fun load(url: String, done: (Bitmap?) -> Unit) {
        thread { done(runCatching { fetch(url) }.getOrNull()) }
    }

    private fun fetch(url: String): Bitmap? {
        val connection = URL(url).openConnection() as? HttpURLConnection ?: return null
        connection.connectTimeout = 10_000
        connection.readTimeout = 10_000
        connection.setRequestProperty("User-Agent", "Nagare/1.0")
        val bytes = try {
            if (connection.contentLength > MAX_BYTES) return null
            connection.inputStream.use { it.readBytes() }
        } finally {
            connection.disconnect()
        }
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        val options = BitmapFactory.Options()
        options.inSampleSize = 1
        while (maxOf(bounds.outWidth, bounds.outHeight) / options.inSampleSize > MAX_SIDE) {
            options.inSampleSize *= 2
        }
        return BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
    }
}
