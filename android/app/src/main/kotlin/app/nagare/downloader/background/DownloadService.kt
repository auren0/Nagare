package app.nagare.downloader.background

import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.util.Log
import app.nagare.downloader.engine.TAG

/** Keeps the process, and with it the Dart queue, alive while there is work. */
class DownloadService : Service() {
    private var wakeLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        instance = this
        val summary = Notices(this).summary(text, channel)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(ID, summary, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
            } else {
                startForeground(ID, summary)
            }
        } catch (e: IllegalStateException) {
            // Android 15 refuses once the day's dataSync time is used up. The
            // downloads go on only while the process lives.
            Log.w(TAG, "service: ${e.message}")
            stopSelf()
            return START_NOT_STICKY
        }
        // Stopping before startForeground would crash, so it happens here.
        if (!wanted) stopSelf() else lock()
        return START_NOT_STICKY
    }

    /** Android 15 allows dataSync services six hours a day. */
    override fun onTimeout(startId: Int, fgsType: Int) {
        wanted = false
        onTimeLimit?.invoke()
        stopSelf()
    }

    override fun onDestroy() {
        wakeLock?.takeIf { it.isHeld }?.release()
        wifiLock?.takeIf { it.isHeld }?.release()
        wakeLock = null
        wifiLock = null
        instance = null
        super.onDestroy()
    }

    private fun lock() {
        if (wakeLock != null) return
        wakeLock = getSystemService(PowerManager::class.java)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "nagare:download")
            // The longest the service can run anyway.
            .apply { acquire(6 * 60 * 60 * 1000L) }
        @Suppress("DEPRECATION")
        wifiLock = applicationContext.getSystemService(WifiManager::class.java)
            .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "nagare:download")
            .apply { acquire() }
    }

    companion object {
        private const val ID = 1

        private var instance: DownloadService? = null
        private var wanted = false
        private var text = ""
        private var channel = ""

        /** Called when the system ends the service because of its time limit. */
        var onTimeLimit: (() -> Unit)? = null

        /** Call on the main thread. */
        fun setActive(context: Context, active: Boolean, text: String, channel: String) {
            wanted = active
            if (active) {
                this.text = text
                this.channel = channel
                // Already running: only the text changes. Starting again from
                // the background may be refused.
                if (instance != null) {
                    context.getSystemService(NotificationManager::class.java)
                        .notify(ID, Notices(context).summary(text, channel))
                    return
                }
                val intent = Intent(context, DownloadService::class.java)
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        context.startForegroundService(intent)
                    } else {
                        context.startService(intent)
                    }
                } catch (e: IllegalStateException) {
                    // Not allowed from the background; downloads go on while the process lives.
                    Log.w(TAG, "service: ${e.message}")
                }
            } else {
                instance?.stopSelf()
            }
        }
    }
}
