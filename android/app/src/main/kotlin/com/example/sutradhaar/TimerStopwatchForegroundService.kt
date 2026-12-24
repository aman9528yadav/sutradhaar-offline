package com.example.sutradhaar

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat

class TimerStopwatchForegroundService : Service() {

    companion object {
        const val CHANNEL_RUNNING = "sutradhaar_timer_running"
        const val CHANNEL_ALARM = "sutradhaar_timer_alarm"
        const val NOTIF_ID_RUNNING = 9101
        const val NOTIF_ID_ALARM = 9102

        const val ACTION_START_TIMER = "ACTION_START_TIMER"
        const val ACTION_PAUSE_TIMER = "ACTION_PAUSE_TIMER"
        const val ACTION_RESUME_TIMER = "ACTION_RESUME_TIMER"
        const val ACTION_STOP_TIMER = "ACTION_STOP_TIMER"

        const val ACTION_START_SW = "ACTION_START_SW"
        const val ACTION_PAUSE_SW = "ACTION_PAUSE_SW"
        const val ACTION_RESUME_SW = "ACTION_RESUME_SW"
        const val ACTION_STOP_SW = "ACTION_STOP_SW"

        const val PREFS_NAME = "sutradhaar_bg_timer_sw"
        const val KEY_MODE = "bg_mode" // "timer" or "stopwatch" or "none"
        const val KEY_RUNNING = "bg_running"
        const val KEY_LABEL = "bg_label"
        const val KEY_TIMER_END_MS = "bg_timer_end_ms"
        const val KEY_TIMER_PAUSED_REM_MS = "bg_timer_paused_rem_ms"
        const val KEY_SW_START_MS = "bg_sw_start_ms"
        const val KEY_SW_ACCUM_MS = "bg_sw_accum_ms"

        var onActionCallback: ((String) -> Unit)? = null
    }

    private val handler = Handler(Looper.getMainLooper())
    private var tickRunnable: Runnable? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        if (action == null) {
            startForegroundCompat(buildCurrentNotification())
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
            return START_NOT_STICKY
        }
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

        when (action) {
            ACTION_START_TIMER -> {
                val endMs = intent.getLongExtra("endMs", System.currentTimeMillis())
                val label = intent.getStringExtra("label") ?: "Timer"
                prefs.edit()
                    .putString(KEY_MODE, "timer")
                    .putBoolean(KEY_RUNNING, true)
                    .putString(KEY_LABEL, label)
                    .putLong(KEY_TIMER_END_MS, endMs)
                    .apply()
                startForegroundCompat(buildCurrentNotification())
                startTicker()
            }
            ACTION_PAUSE_TIMER -> {
                val endMs = prefs.getLong(KEY_TIMER_END_MS, System.currentTimeMillis())
                val remMs = (endMs - System.currentTimeMillis()).coerceAtLeast(0L)
                prefs.edit()
                    .putBoolean(KEY_RUNNING, false)
                    .putLong(KEY_TIMER_PAUSED_REM_MS, remMs)
                    .apply()
                stopTicker()
                startForegroundCompat(buildCurrentNotification())
                onActionCallback?.invoke("timer_paused")
            }
            ACTION_RESUME_TIMER -> {
                val remMs = prefs.getLong(KEY_TIMER_PAUSED_REM_MS, 0L)
                val endMs = System.currentTimeMillis() + remMs
                prefs.edit()
                    .putBoolean(KEY_RUNNING, true)
                    .putLong(KEY_TIMER_END_MS, endMs)
                    .apply()
                startTicker()
                startForegroundCompat(buildCurrentNotification())
                onActionCallback?.invoke("timer_resumed")
            }
            ACTION_STOP_TIMER -> {
                prefs.edit().putString(KEY_MODE, "none").putBoolean(KEY_RUNNING, false).apply()
                stopTicker()
                startForegroundCompat(buildCurrentNotification())
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
                onActionCallback?.invoke("timer_stopped")
            }
            ACTION_START_SW -> {
                val startMs = intent.getLongExtra("startMs", System.currentTimeMillis())
                val accumMs = intent.getLongExtra("accumMs", 0L)
                prefs.edit()
                    .putString(KEY_MODE, "stopwatch")
                    .putBoolean(KEY_RUNNING, true)
                    .putString(KEY_LABEL, "Stopwatch")
                    .putLong(KEY_SW_START_MS, startMs)
                    .putLong(KEY_SW_ACCUM_MS, accumMs)
                    .apply()
                startForegroundCompat(buildCurrentNotification())
                startTicker()
            }
            ACTION_PAUSE_SW -> {
                val startMs = prefs.getLong(KEY_SW_START_MS, System.currentTimeMillis())
                val accumMs = prefs.getLong(KEY_SW_ACCUM_MS, 0L)
                val totalMs = accumMs + (System.currentTimeMillis() - startMs).coerceAtLeast(0L)
                prefs.edit()
                    .putBoolean(KEY_RUNNING, false)
                    .putLong(KEY_SW_ACCUM_MS, totalMs)
                    .apply()
                stopTicker()
                startForegroundCompat(buildCurrentNotification())
                onActionCallback?.invoke("sw_paused")
            }
            ACTION_RESUME_SW -> {
                prefs.edit()
                    .putBoolean(KEY_RUNNING, true)
                    .putLong(KEY_SW_START_MS, System.currentTimeMillis())
                    .apply()
                startTicker()
                startForegroundCompat(buildCurrentNotification())
                onActionCallback?.invoke("sw_resumed")
            }
            ACTION_STOP_SW -> {
                prefs.edit().putString(KEY_MODE, "none").putBoolean(KEY_RUNNING, false).apply()
                stopTicker()
                startForegroundCompat(buildCurrentNotification())
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
                onActionCallback?.invoke("sw_stopped")
            }
        }
        return START_STICKY
    }

    private fun startForegroundCompat(notification: Notification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIF_ID_RUNNING,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(NOTIF_ID_RUNNING, notification)
        }
    }

    private fun startTicker() {
        stopTicker()
        tickRunnable = object : Runnable {
            override fun run() {
                val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val mode = prefs.getString(KEY_MODE, "none")
                val running = prefs.getBoolean(KEY_RUNNING, false)
                if (!running || mode == "none") return

                if (mode == "timer") {
                    val endMs = prefs.getLong(KEY_TIMER_END_MS, 0L)
                    if (System.currentTimeMillis() >= endMs) {
                        prefs.edit().putString(KEY_MODE, "none").putBoolean(KEY_RUNNING, false).apply()
                        fireTimerCompleteAlarm(prefs.getString(KEY_LABEL, "Timer") ?: "Timer")
                        stopForeground(STOP_FOREGROUND_REMOVE)
                        stopSelf()
                        onActionCallback?.invoke("timer_completed")
                        return
                    }
                }
                updateNotification()
                handler.postDelayed(this, 1000L)
            }
        }
        handler.postDelayed(tickRunnable!!, 1000L)
    }

    private fun stopTicker() {
        tickRunnable?.let { handler.removeCallbacks(it) }
        tickRunnable = null
    }

    private fun updateNotification() {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.notify(NOTIF_ID_RUNNING, buildCurrentNotification())
    }

    private fun buildCurrentNotification(): Notification {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val mode = prefs.getString(KEY_MODE, "timer") ?: "timer"
        val running = prefs.getBoolean(KEY_RUNNING, false)
        val label = prefs.getString(KEY_LABEL, if (mode == "timer") "Timer" else "Stopwatch") ?: "Timer"

        val contentText = if (mode == "timer") {
            val remMs = if (running) {
                (prefs.getLong(KEY_TIMER_END_MS, System.currentTimeMillis()) - System.currentTimeMillis()).coerceAtLeast(0L)
            } else {
                prefs.getLong(KEY_TIMER_PAUSED_REM_MS, 0L)
            }
            val status = if (running) "Running" else "Paused"
            "$status • ${formatDuration(remMs)}"
        } else {
            val elapsedMs = if (running) {
                prefs.getLong(KEY_SW_ACCUM_MS, 0L) +
                    (System.currentTimeMillis() - prefs.getLong(KEY_SW_START_MS, System.currentTimeMillis())).coerceAtLeast(0L)
            } else {
                prefs.getLong(KEY_SW_ACCUM_MS, 0L)
            }
            val status = if (running) "Running" else "Paused"
            "$status • ${formatDuration(elapsedMs)}"
        }

        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPi = PendingIntent.getActivity(
            this,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val builder = NotificationCompat.Builder(this, CHANNEL_RUNNING)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(label)
            .setContentText(contentText)
            .setOngoing(running)
            .setOnlyAlertOnce(true)
            .setSilent(true)
            .setContentIntent(contentPi)
            .setPriority(NotificationCompat.PRIORITY_LOW)

        if (mode == "timer") {
            if (running) {
                builder.addAction(0, "Pause", servicePendingIntent(ACTION_PAUSE_TIMER, 1))
            } else {
                builder.addAction(0, "Resume", servicePendingIntent(ACTION_RESUME_TIMER, 2))
            }
            builder.addAction(0, "Stop", servicePendingIntent(ACTION_STOP_TIMER, 3))
        } else {
            if (running) {
                builder.addAction(0, "Pause", servicePendingIntent(ACTION_PAUSE_SW, 4))
            } else {
                builder.addAction(0, "Resume", servicePendingIntent(ACTION_RESUME_SW, 5))
            }
            builder.addAction(0, "Stop", servicePendingIntent(ACTION_STOP_SW, 6))
        }

        return builder.build()
    }

    private fun fireTimerCompleteAlarm(label: String) {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPi = PendingIntent.getActivity(
            this,
            10,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val notif = NotificationCompat.Builder(this, CHANNEL_ALARM)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("$label Complete")
            .setContentText("Your timer has finished.")
            .setAutoCancel(true)
            .setContentIntent(contentPi)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .build()
        nm.notify(NOTIF_ID_ALARM, notif)
    }

    private fun servicePendingIntent(action: String, reqCode: Int): PendingIntent {
        val intent = Intent(this, TimerStopwatchForegroundService::class.java).apply {
            this.action = action
        }
        return PendingIntent.getService(
            this,
            reqCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun formatDuration(ms: Long): String {
        val totalSec = (ms / 1000L).coerceAtLeast(0L)
        val hrs = totalSec / 3600L
        val mins = (totalSec % 3600L) / 60L
        val secs = totalSec % 60L
        return if (hrs > 0) {
            String.format("%02d:%02d:%02d", hrs, mins, secs)
        } else {
            String.format("%02d:%02d", mins, secs)
        }
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            val runningChannel = NotificationChannel(
                CHANNEL_RUNNING,
                "Timer & Stopwatch",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Persistent notification for active timer and stopwatch"
                setSound(null, null)
            }
            val alarmSound = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            val alarmChannel = NotificationChannel(
                CHANNEL_ALARM,
                "Timer Alarms",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Alerts when a timer finishes"
                setSound(
                    alarmSound,
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
            }
            nm.createNotificationChannel(runningChannel)
            nm.createNotificationChannel(alarmChannel)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        stopTicker()
        super.onDestroy()
    }
}
