package com.example.sutradhaar

import android.Manifest
import android.app.Activity
import android.app.RecoverableSecurityException
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.provider.Settings
import android.view.WindowManager
import android.webkit.MimeTypeMap
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val CHANNEL = "sutradhaar/timer_stopwatch_bg"
        private const val PRIVACY_CHANNEL = "sutradhaar/security_privacy"
        private const val VAULT_CHANNEL = "sutradhaar/hidden_vault"
        private const val UPDATER_CHANNEL = "sutradhaar/app_updater"
        private const val REQ_NOTIF = 4011
        private const val REQ_VAULT_PICK = 4021
        private const val REQ_VAULT_DELETE = 4022
        private const val REQ_VAULT_VIDEO = 4023
    }

    private var methodChannel: MethodChannel? = null
    private var privacyChannel: MethodChannel? = null
    private var vaultChannel: MethodChannel? = null
    private var updaterChannel: MethodChannel? = null
    private var pendingPermResult: MethodChannel.Result? = null
    private var pendingVaultPickResult: MethodChannel.Result? = null
    private var pendingVaultDestDir: String? = null
    private var pendingVaultDeleteResult: MethodChannel.Result? = null
    private var pendingVaultDeleteMediaUri: Uri? = null
    private var pendingVaultVideoResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel = channel

        val secChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PRIVACY_CHANNEL)
        privacyChannel = secChannel
        secChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "setScreenPrivacy" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    runOnUiThread {
                        if (enabled) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(true)
                    }
                }
                else -> result.notImplemented()
            }
        }

        val appUpdaterChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATER_CHANNEL)
        updaterChannel = appUpdaterChannel
        appUpdaterChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "canRequestPackageInstalls" -> {
                    val granted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        packageManager.canRequestPackageInstalls()
                    } else {
                        true
                    }
                    result.success(granted)
                }
                "openUnknownSourcesSettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        try {
                            val intent = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES).apply {
                                data = Uri.parse("package:$packageName")
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("SETTINGS_OPEN_FAILED", e.message ?: "Unable to open install permissions", null)
                        }
                    } else {
                        result.success(true)
                    }
                }
                "installApk" -> {
                    val path = call.argument<String>("path")
                    if (path.isNullOrEmpty()) {
                        result.error("INVALID_PATH", "APK file path is required", null)
                        return@setMethodCallHandler
                    }
                    val file = File(path)
                    if (!file.exists()) {
                        result.error("FILE_NOT_FOUND", "APK file not found", null)
                        return@setMethodCallHandler
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
                        result.error("PERMISSION_REQUIRED", "Allow installing unknown apps first", null)
                        return@setMethodCallHandler
                    }
                    try {
                        val uri = FileProvider.getUriForFile(
                            this,
                            "${packageName}.apk_updater.fileprovider",
                            file
                        )
                        val intent = Intent(Intent.ACTION_VIEW).apply {
                            setDataAndType(uri, "application/vnd.android.package-archive")
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("INSTALL_INTENT_FAILED", e.message ?: "Unable to launch installer", null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        val hVaultChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VAULT_CHANNEL)
        vaultChannel = hVaultChannel
        hVaultChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "pickAndImportFile" -> {
                    val category = call.argument<String>("category") ?: "documents"
                    val destDir = call.argument<String>("destDir")
                    if (destDir.isNullOrEmpty()) {
                        result.error("INVALID_ARGS", "Destination directory is required", null)
                        return@setMethodCallHandler
                    }
                    if (pendingVaultPickResult != null) {
                        result.error("BUSY", "File picker is already active", null)
                        return@setMethodCallHandler
                    }
                    pendingVaultPickResult = result
                    pendingVaultDestDir = destDir
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        addFlags(
                            Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                                Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
                        )
                        when (category) {
                            "photos" -> type = "image/*"
                            "videos" -> type = "video/*"
                            "audio" -> type = "audio/*"
                            else -> {
                                type = "*/*"
                                putExtra(
                                    Intent.EXTRA_MIME_TYPES,
                                    arrayOf(
                                        "application/pdf",
                                        "application/msword",
                                        "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                                        "text/plain"
                                    )
                                )
                            }
                        }
                    }
                    try {
                        startActivityForResult(intent, REQ_VAULT_PICK)
                    } catch (e: Exception) {
                        pendingVaultPickResult = null
                        pendingVaultDestDir = null
                        result.error("PICKER_FAILED", e.message ?: "Unable to open file picker", null)
                    }
                }
                "deleteOriginalFile" -> {
                    val sourceUriStr = call.argument<String>("sourceUri")
                    if (sourceUriStr.isNullOrEmpty()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    if (pendingVaultDeleteResult != null) {
                        result.error("BUSY", "Delete confirmation is already active", null)
                        return@setMethodCallHandler
                    }
                    deleteOriginalUri(Uri.parse(sourceUriStr), result)
                }
                "openNativeVideo" -> {
                    val path = call.argument<String>("path")
                    val title = call.argument<String>("title") ?: "Vault Video"
                    if (path.isNullOrEmpty() || !File(path).exists()) {
                        result.error("NOT_FOUND", "Video file not found", null)
                        return@setMethodCallHandler
                    }
                    if (pendingVaultVideoResult != null) {
                        result.error("BUSY", "Video player is already open", null)
                        return@setMethodCallHandler
                    }
                    pendingVaultVideoResult = result
                    val flagSecure = (window.attributes.flags and WindowManager.LayoutParams.FLAG_SECURE) != 0
                    val intent = Intent(this, VaultVideoActivity::class.java).apply {
                        putExtra(VaultVideoActivity.EXTRA_VIDEO_PATH, path)
                        putExtra(VaultVideoActivity.EXTRA_VIDEO_TITLE, title)
                        putExtra(VaultVideoActivity.EXTRA_FLAG_SECURE, flagSecure)
                    }
                    startActivityForResult(intent, REQ_VAULT_VIDEO)
                }
                "getPdfPageCount" -> {
                    val path = call.argument<String>("path")
                    if (path.isNullOrEmpty() || !File(path).exists()) {
                        result.error("NOT_FOUND", "PDF file not found", null)
                        return@setMethodCallHandler
                    }
                    Thread {
                        try {
                            val pfd = ParcelFileDescriptor.open(File(path), ParcelFileDescriptor.MODE_READ_ONLY)
                            pfd.use { fd ->
                                PdfRenderer(fd).use { renderer ->
                                    val count = renderer.pageCount
                                    runOnUiThread { result.success(count) }
                                }
                            }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("PDF_ERROR", e.message ?: "Failed to read PDF", null)
                            }
                        }
                    }.start()
                }
                "renderPdfPage" -> {
                    val path = call.argument<String>("path")
                    val pageIndex = call.argument<Int>("pageIndex") ?: 0
                    val targetWidth = (call.argument<Int>("width") ?: 1080).coerceIn(300, 2200)
                    if (path.isNullOrEmpty() || !File(path).exists()) {
                        result.error("NOT_FOUND", "PDF file not found", null)
                        return@setMethodCallHandler
                    }
                    Thread {
                        try {
                            val pfd = ParcelFileDescriptor.open(File(path), ParcelFileDescriptor.MODE_READ_ONLY)
                            pfd.use { fd ->
                                PdfRenderer(fd).use { renderer ->
                                    if (pageIndex < 0 || pageIndex >= renderer.pageCount) {
                                        runOnUiThread { result.error("OUT_OF_RANGE", "Invalid PDF page", null) }
                                    } else {
                                        renderer.openPage(pageIndex).use { page ->
                                            val ratio = page.height.toFloat() / page.width.toFloat().coerceAtLeast(1f)
                                            val targetHeight = (targetWidth * ratio).toInt().coerceAtLeast(1)
                                            val bitmap = Bitmap.createBitmap(
                                                targetWidth,
                                                targetHeight,
                                                Bitmap.Config.ARGB_8888
                                            )
                                            try {
                                                val canvas = Canvas(bitmap)
                                                canvas.drawColor(Color.WHITE)
                                                page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                                                val baos = ByteArrayOutputStream()
                                                bitmap.compress(Bitmap.CompressFormat.PNG, 95, baos)
                                                val bytes = baos.toByteArray()
                                                runOnUiThread { result.success(bytes) }
                                            } finally {
                                                bitmap.recycle()
                                            }
                                        }
                                    }
                                }
                            }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("PDF_RENDER_ERROR", e.message ?: "Failed to render PDF page", null)
                            }
                        }
                    }.start()
                }
                "restoreToDevice" -> {
                    val path = call.argument<String>("path")
                    val name = call.argument<String>("name") ?: "restored_file"
                    val category = call.argument<String>("category") ?: "documents"
                    if (path.isNullOrEmpty() || !File(path).exists()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    Thread {
                        val restored = restoreFileToPublicStorage(File(path), name, category)
                        runOnUiThread { result.success(restored) }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }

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

    private fun queryDisplayName(uri: Uri): String? {
        return try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (idx >= 0) cursor.getString(idx) else null
                } else {
                    null
                }
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun deleteOriginalUri(uri: Uri, result: MethodChannel.Result) {
        if (uri.scheme == "file" && uri.path != null) {
            val deleted = try {
                File(uri.path!!).delete()
            } catch (_: Exception) {
                false
            }
            result.success(deleted)
            return
        }

        // 1. Resolve MediaStore URI when available (Android 10+)
        val mediaUri: Uri? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            try {
                MediaStore.getMediaUri(this, uri)
            } catch (_: Exception) {
                null
            }
        } else {
            null
        }

        if (mediaUri != null) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                try {
                    val pendingIntent = MediaStore.createDeleteRequest(contentResolver, listOf(mediaUri))
                    pendingVaultDeleteResult = result
                    pendingVaultDeleteMediaUri = mediaUri
                    startIntentSenderForResult(
                        pendingIntent.intentSender,
                        REQ_VAULT_DELETE,
                        null,
                        0,
                        0,
                        0
                    )
                    return
                } catch (_: Exception) {
                    // Fall through to DocumentsContract / ContentResolver delete (e.g. non-media Downloads URIs)
                }
            } else if (Build.VERSION.SDK_INT == Build.VERSION_CODES.Q) {
                try {
                    val rows = contentResolver.delete(mediaUri, null, null)
                    if (rows > 0) {
                        result.success(true)
                        return
                    }
                } catch (rse: RecoverableSecurityException) {
                    try {
                        pendingVaultDeleteResult = result
                        pendingVaultDeleteMediaUri = mediaUri
                        startIntentSenderForResult(
                            rse.userAction.actionIntent.intentSender,
                            REQ_VAULT_DELETE,
                            null,
                            0,
                            0,
                            0
                        )
                        return
                    } catch (_: Exception) {
                        pendingVaultDeleteResult = null
                        pendingVaultDeleteMediaUri = null
                    }
                } catch (_: Exception) {
                    // Fall through
                }
            }
        }

        // 2. Try SAF DocumentsContract deletion (PDFs, Downloads, ExternalStorage, API < 29)
        try {
            if (DocumentsContract.isDocumentUri(this, uri)) {
                if (DocumentsContract.deleteDocument(contentResolver, uri)) {
                    result.success(true)
                    return
                }
            }
        } catch (_: Exception) {
            // Fall through
        }

        // 3. Direct ContentResolver delete fallback
        val deleted = try {
            contentResolver.delete(uri, null, null) > 0
        } catch (_: Exception) {
            false
        }
        result.success(deleted)
    }

    private fun restoreFileToPublicStorage(sourceFile: File, displayName: String, category: String): Boolean {
        return try {
            val safeName = displayName.replace(Regex("[^a-zA-Z0-9._-]"), "_")
            val ext = safeName.substringAfterLast('.', "").lowercase()
            val guessedMime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext)
                ?: when (category) {
                    "photos" -> "image/jpeg"
                    "videos" -> "video/mp4"
                    "audio" -> "audio/mpeg"
                    else -> if (ext == "pdf") "application/pdf" else "application/octet-stream"
                }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val (collectionUri, relativePath) = when (category) {
                    "photos" -> MediaStore.Images.Media.EXTERNAL_CONTENT_URI to "${Environment.DIRECTORY_PICTURES}/Sutradhaar Restored"
                    "videos" -> MediaStore.Video.Media.EXTERNAL_CONTENT_URI to "${Environment.DIRECTORY_MOVIES}/Sutradhaar Restored"
                    "audio" -> MediaStore.Audio.Media.EXTERNAL_CONTENT_URI to "${Environment.DIRECTORY_MUSIC}/Sutradhaar Restored"
                    else -> MediaStore.Downloads.EXTERNAL_CONTENT_URI to "${Environment.DIRECTORY_DOWNLOADS}/Sutradhaar Restored"
                }

                val values = ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, safeName)
                    put(MediaStore.MediaColumns.MIME_TYPE, guessedMime)
                    put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
                    put(MediaStore.MediaColumns.IS_PENDING, 1)
                }

                val outUri = contentResolver.insert(collectionUri, values) ?: return false
                try {
                    contentResolver.openOutputStream(outUri)?.use { outStream ->
                        FileInputStream(sourceFile).use { inStream ->
                            inStream.copyTo(outStream)
                        }
                    } ?: run {
                        contentResolver.delete(outUri, null, null)
                        return false
                    }
                    values.clear()
                    values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                    contentResolver.update(outUri, values, null, null)
                    true
                } catch (e: Exception) {
                    try { contentResolver.delete(outUri, null, null) } catch (_: Exception) {}
                    false
                }
            } else {
                val baseDir = when (category) {
                    "photos" -> Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
                    "videos" -> Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES)
                    "audio" -> Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MUSIC)
                    else -> Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
                }
                val targetDir = File(baseDir, "Sutradhaar Restored")
                if (!targetDir.exists()) targetDir.mkdirs()
                var outFile = File(targetDir, safeName)
                if (outFile.exists()) {
                    outFile = File(targetDir, "${System.currentTimeMillis()}_$safeName")
                }
                FileInputStream(sourceFile).use { inStream ->
                    FileOutputStream(outFile).use { outStream ->
                        inStream.copyTo(outStream)
                    }
                }
                MediaScannerConnection.scanFile(this, arrayOf(outFile.absolutePath), arrayOf(guessedMime), null)
                true
            }
        } catch (_: Exception) {
            false
        }
    }

    @Deprecated("Required for FlutterFragmentActivity intent results")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        when (requestCode) {
            REQ_VAULT_PICK -> {
                val res = pendingVaultPickResult
                val destDir = pendingVaultDestDir
                pendingVaultPickResult = null
                pendingVaultDestDir = null
                if (res == null) return

                val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
                if (uri == null || destDir.isNullOrEmpty()) {
                    res.success(null)
                    return
                }

                try {
                    val grantFlags = (data?.flags ?: 0) and
                        (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
                    if (grantFlags != 0) {
                        contentResolver.takePersistableUriPermission(uri, grantFlags)
                    }
                } catch (_: Exception) {}

                Thread {
                    try {
                        val fileName = queryDisplayName(uri) ?: "vault_item_${System.currentTimeMillis()}"
                        val safeName = fileName.replace(Regex("[^a-zA-Z0-9._-]"), "_")
                        val outDir = File(destDir)
                        if (!outDir.exists()) outDir.mkdirs()
                        val outFile = File(outDir, "vault_${System.currentTimeMillis()}_$safeName")

                        val input = contentResolver.openInputStream(uri)
                        if (input == null) {
                            runOnUiThread {
                                res.error("READ_FAILED", "Could not open selected file", null)
                            }
                            return@Thread
                        }
                        input.use { inStream ->
                            FileOutputStream(outFile).use { outStream ->
                                inStream.copyTo(outStream)
                            }
                        }
                        runOnUiThread {
                            res.success(
                                mapOf(
                                    "name" to fileName,
                                    "savedPath" to outFile.absolutePath,
                                    "sourceUri" to uri.toString()
                                )
                            )
                        }
                    } catch (e: Exception) {
                        runOnUiThread {
                            res.error("IMPORT_FAILED", e.message ?: "Import failed", null)
                        }
                    }
                }.start()
            }
            REQ_VAULT_DELETE -> {
                val res = pendingVaultDeleteResult
                val mediaUri = pendingVaultDeleteMediaUri
                pendingVaultDeleteResult = null
                pendingVaultDeleteMediaUri = null
                if (res == null) return

                if (resultCode != Activity.RESULT_OK) {
                    res.success(false)
                    return
                }

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    res.success(true)
                } else if (Build.VERSION.SDK_INT == Build.VERSION_CODES.Q && mediaUri != null) {
                    val deleted = try {
                        contentResolver.delete(mediaUri, null, null) > 0
                    } catch (_: Exception) {
                        false
                    }
                    res.success(deleted)
                } else {
                    res.success(false)
                }
            }
            REQ_VAULT_VIDEO -> {
                val res = pendingVaultVideoResult
                pendingVaultVideoResult = null
                if (res != null) {
                    val backgrounded = resultCode == Activity.RESULT_OK &&
                        (data?.getBooleanExtra(VaultVideoActivity.EXTRA_BACKGROUNDED, false) == true)
                    res.success(backgrounded)
                }
            }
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
