package com.example.sutradhaar

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CHANNEL = "sutradhaar/timer_stopwatch_bg"
        private const val REQ_NOTIF = 4011
    }

    private var methodChannel: MethodChannel? = null
    private var pendingPermResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel

        TimerStopwatchForegroundService.onActionCallback = { event ->
            runOnUiThread {
                channel.invokeMethod("onServiceEvent", event)
            }
        }

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "requestNotificationPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.POST_NOTIFICATIONS
                        ) == PackageManager.PERMISSION_GRANTED
                        if (granted) {
                            result.success(true)
                        } else {
                            pendingPermResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                REQ_NOTIF
                            )
                        }
                    } else {
                        result.success(true)
                    }
                }
                "startTimer" -> {
                    val endMs = (call.argument<Number>("endMs"))?.toLong() ?: System.currentTimeMillis()
                    val label = call.argument<String>("label") ?: "Timer"
                    startBgService(
                        TimerStopwatchForegroundService.ACTION_START_TIMER,
                        endMs = endMs,
                        label = label
                    )
                    result.success(true)
                }
                "pauseTimer" -> {
                    startBgService(TimerStopwatchForegroundService.ACTION_PAUSE_TIMER)
                    result.success(true)
                }
                "resumeTimer" -> {
                    startBgService(TimerStopwatchForegroundService.ACTION_RESUME_TIMER)
                    result.success(true)
                }
                "stopTimer" -> {
                    startBgService(TimerStopwatchForegroundService.ACTION_STOP_TIMER)
                    result.success(true)
                }
                "startStopwatch" -> {
                    val startMs = (call.argument<Number>("startMs"))?.toLong() ?: System.currentTimeMillis()
                    val accumMs = (call.argument<Number>("accumMs"))?.toLong() ?: 0L
                    startBgService(
                        TimerStopwatchForegroundService.ACTION_START_SW,
                        startMs = startMs,
                        accumMs = accumMs
                    )
                    result.success(true)
                }
                "pauseStopwatch" -> {
                    startBgService(TimerStopwatchForegroundService.ACTION_PAUSE_SW)
                    result.success(true)
                }
                "resumeStopwatch" -> {
                    startBgService(TimerStopwatchForegroundService.ACTION_RESUME_SW)
                    result.success(true)
                }
                "stopStopwatch" -> {
                    startBgService(TimerStopwatchForegroundService.ACTION_STOP_SW)
                    result.success(true)
                }
                "getBackgroundState" -> {
                    val prefs = getSharedPreferences(
                        TimerStopwatchForegroundService.PREFS_NAME,
                        Context.MODE_PRIVATE
                    )
                    result.success(
                        mapOf(
                            "mode" to (prefs.getString(TimerStopwatchForegroundService.KEY_MODE, "none") ?: "none"),
                            "running" to prefs.getBoolean(TimerStopwatchForegroundService.KEY_RUNNING, false),
                            "label" to (prefs.getString(TimerStopwatchForegroundService.KEY_LABEL, "") ?: ""),
                            "timerEndMs" to prefs.getLong(TimerStopwatchForegroundService.KEY_TIMER_END_MS, 0L),
                            "timerPausedRemMs" to prefs.getLong(TimerStopwatchForegroundService.KEY_TIMER_PAUSED_REM_MS, 0L),
                            "swStartMs" to prefs.getLong(TimerStopwatchForegroundService.KEY_SW_START_MS, 0L),
                            "swAccumMs" to prefs.getLong(TimerStopwatchForegroundService.KEY_SW_ACCUM_MS, 0L)
                        )
                    )
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startBgService(
        action: String,
        endMs: Long = 0L,
        label: String? = null,
        startMs: Long = 0L,
        accumMs: Long = 0L
    ) {
        val intent = Intent(this, TimerStopwatchForegroundService::class.java).apply {
            this.action = action
            if (endMs > 0L) putExtra("endMs", endMs)
            if (label != null) putExtra("label", label)
            if (startMs > 0L) putExtra("startMs", startMs)
            if (accumMs > 0L) putExtra("accumMs", accumMs)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            ContextCompat.startForegroundService(this, intent)
        } else {
            startService(intent)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_NOTIF) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermResult?.success(granted)
            pendingPermResult = null
        }
    }
}
