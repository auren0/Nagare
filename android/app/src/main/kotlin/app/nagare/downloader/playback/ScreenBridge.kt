package app.nagare.downloader.playback

import android.app.Activity
import android.app.PictureInPictureParams
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioManager
import android.os.Build
import android.provider.Settings
import android.util.Log
import android.util.Rational
import app.nagare.downloader.engine.ScreenEvents
import app.nagare.downloader.engine.ScreenHostApi
import app.nagare.downloader.engine.TAG
import io.flutter.plugin.common.BinaryMessenger
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlin.math.roundToInt

/** Brightness, media volume and picture-in-picture of the activity on screen. */
class ScreenBridge(
    private val context: Context,
    messenger: BinaryMessenger,
    private val activity: () -> Activity?,
) : ScreenHostApi {
    private val events = ScreenEvents(messenger)
    private val scope = CoroutineScope(Dispatchers.Main.immediate)
    private val audio = context.getSystemService(AudioManager::class.java)
    private var pipAllowed = false
    private var aspect = Rational(16, 9)

    override fun brightness(): Double {
        val window = activity()?.window?.attributes?.screenBrightness ?: -1f
        if (window >= 0) return window.toDouble()
        // The window follows the system; its setting is the closest to read.
        val system = Settings.System.getInt(context.contentResolver, Settings.System.SCREEN_BRIGHTNESS, 128)
        return (system / 255.0).coerceIn(0.0, 1.0)
    }

    override fun setBrightness(value: Double?) {
        val window = activity()?.window ?: return
        window.attributes = window.attributes.apply {
            // Never fully dark: the gesture to undo it could not be seen.
            screenBrightness = value?.toFloat()?.coerceIn(0.02f, 1f) ?: -1f
        }
    }

    override fun volume(): Double {
        val max = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        return if (max == 0) 0.0 else audio.getStreamVolume(AudioManager.STREAM_MUSIC).toDouble() / max
    }

    override fun setVolume(value: Double) {
        val max = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        try {
            audio.setStreamVolume(AudioManager.STREAM_MUSIC, (value * max).roundToInt(), 0)
        } catch (e: SecurityException) {
            // "Do not disturb" may refuse the change.
            Log.w(TAG, "volume: ${e.message}")
        }
    }

    override fun setPip(allowed: Boolean, aspectRatio: Double) {
        pipAllowed = allowed
        // The system refuses anything wider or taller than 2.39:1.
        if (aspectRatio > 0) aspect = Rational((aspectRatio.coerceIn(0.42, 2.39) * 1000).roundToInt(), 1000)
        val screen = activity() ?: return
        if (supported()) screen.setPictureInPictureParams(params())
    }

    override fun enterPip() {
        val screen = activity() ?: return
        if (supported()) screen.enterPictureInPictureMode(params())
    }

    /** Home was pressed; Android 12+ enters by itself. */
    fun onUserLeave() {
        if (pipAllowed && Build.VERSION.SDK_INT < Build.VERSION_CODES.S) enterPip()
    }

    fun onPipChanged(inPip: Boolean, closed: Boolean) {
        scope.launch {
            runCatching {
                events.onPipChanged(inPip)
                if (closed) events.onPipDismissed()
            }
        }
    }

    private fun supported() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
        context.packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)

    private fun params(): PictureInPictureParams {
        val builder = PictureInPictureParams.Builder().setAspectRatio(aspect)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) builder.setAutoEnterEnabled(pipAllowed)
        return builder.build()
    }
}
