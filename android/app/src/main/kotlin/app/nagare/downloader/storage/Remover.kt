package app.nagare.downloader.storage

import android.app.RecoverableSecurityException
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import app.nagare.downloader.engine.EngineHost
import java.io.File
import java.io.FileNotFoundException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/** Deletes what [Publisher] made. A file that is already gone counts as deleted. */
class Remover(private val host: EngineHost) {
    private val context = host.appContext

    /** True if the file is gone, false if the user refused. */
    suspend fun delete(location: String): Boolean {
        // Android 9 and older write into public folders.
        host.ensureStoragePermission()
        if (!location.startsWith("content://")) return deletePlain(File(location))
        val uri = mediaUri(location)
        return try {
            withContext(Dispatchers.IO) { context.contentResolver.delete(uri, null, null) }
            true
        } catch (e: SecurityException) {
            // After a reinstall the app no longer owns its files: the system asks.
            askAndDelete(uri, e)
        }
    }

    /** A file that cannot be checked, say for lack of access, is not missing. */
    suspend fun missing(locations: List<String>): List<String> = withContext(Dispatchers.IO) {
        locations.filter { location ->
            if (!location.startsWith("content://")) return@filter !File(location).exists()
            try {
                context.contentResolver.openAssetFileDescriptor(mediaUri(location), "r")?.close()
                false
            } catch (e: FileNotFoundException) {
                true
            } catch (e: IllegalArgumentException) {
                true
            } catch (e: Exception) {
                false
            }
        }
    }

    private suspend fun askAndDelete(uri: Uri, error: SecurityException): Boolean {
        val resolver = context.contentResolver
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val request = MediaStore.createDeleteRequest(resolver, listOf(uri))
            return host.confirm(request.intentSender)
        }
        if (Build.VERSION.SDK_INT == Build.VERSION_CODES.Q && error is RecoverableSecurityException) {
            if (!host.confirm(error.userAction.actionIntent.intentSender)) return false
            withContext(Dispatchers.IO) { resolver.delete(uri, null, null) }
            return true
        }
        throw error
    }

    private fun deletePlain(file: File): Boolean {
        if (!file.exists()) return true
        check(file.delete()) { "Cannot delete the file" }
        MediaScannerConnection.scanFile(context, arrayOf(file.path), null, null)
        return true
    }
}
