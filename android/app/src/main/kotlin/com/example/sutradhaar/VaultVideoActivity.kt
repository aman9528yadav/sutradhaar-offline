package com.example.sutradhaar

import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.net.Uri
import android.os.Bundle
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.ImageButton
import android.widget.LinearLayout
import android.widget.MediaController
import android.widget.ProgressBar
import android.widget.TextView
import android.widget.Toast
import android.widget.VideoView
import java.io.File

class VaultVideoActivity : Activity() {
    companion object {
        const val EXTRA_VIDEO_PATH = "videoPath"
        const val EXTRA_VIDEO_TITLE = "videoTitle"
        const val EXTRA_FLAG_SECURE = "flagSecure"
        const val EXTRA_BACKGROUNDED = "backgrounded"
    }

    private lateinit var videoView: VideoView
    private var lastPositionMs: Int = 0
    private var leftToBackground: Boolean = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        if (intent.getBooleanExtra(EXTRA_FLAG_SECURE, true)) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
        window.statusBarColor = Color.BLACK
        window.navigationBarColor = Color.BLACK

        val videoPath = intent.getStringExtra(EXTRA_VIDEO_PATH)
        val videoTitle = intent.getStringExtra(EXTRA_VIDEO_TITLE) ?: "Vault Video"

        if (videoPath.isNullOrEmpty() || !File(videoPath).exists()) {
            Toast.makeText(this, "Video file not found", Toast.LENGTH_SHORT).show()
            finish()
            return
        }

        val root = FrameLayout(this).apply {
            setBackgroundColor(Color.BLACK)
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
        }

        videoView = VideoView(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT,
                Gravity.CENTER
            )
        }

        val progress = ProgressBar(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.CENTER
            )
        }

        val topBar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setBackgroundColor(Color.argb(170, 0, 0, 0))
            val padH = dp(12)
            val padV = dp(10)
            setPadding(padH, padV + statusBarOffset(), padH, padV)
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.TOP
            )
        }

        val backBtn = ImageButton(this).apply {
            setImageResource(android.R.drawable.ic_menu_revert)
            setColorFilter(Color.WHITE)
            setBackgroundColor(Color.TRANSPARENT)
            contentDescription = "Back"
            setPadding(dp(8), dp(8), dp(12), dp(8))
            setOnClickListener { finish() }
        }

        val titleView = TextView(this).apply {
            text = videoTitle
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
            typeface = Typeface.DEFAULT_BOLD
            maxLines = 1
            layoutParams = LinearLayout.LayoutParams(
                0,
                LinearLayout.LayoutParams.WRAP_CONTENT,
                1f
            )
        }

        topBar.addView(backBtn)
        topBar.addView(titleView)

        root.addView(videoView)
        root.addView(progress)
        root.addView(topBar)
        setContentView(root)

        val controller = MediaController(this)
        controller.setAnchorView(videoView)
        videoView.setMediaController(controller)

        if (savedInstanceState != null) {
            lastPositionMs = savedInstanceState.getInt("pos", 0)
        }

        videoView.setOnPreparedListener { mp ->
            progress.visibility = View.GONE
            if (lastPositionMs > 0) {
                mp.seekTo(lastPositionMs)
            }
            mp.isLooping = false
            videoView.start()
            controller.show(2500)
        }

        videoView.setOnErrorListener { _, _, _ ->
            progress.visibility = View.GONE
            Toast.makeText(this, "Unable to play this video format", Toast.LENGTH_SHORT).show()
            true
        }

        videoView.setVideoURI(Uri.fromFile(File(videoPath)))
    }

    override fun onPause() {
        super.onPause()
        if (::videoView.isInitialized && videoView.isPlaying) {
            lastPositionMs = videoView.currentPosition
            videoView.pause()
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        if (::videoView.isInitialized) {
            outState.putInt("pos", videoView.currentPosition)
        }
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        leftToBackground = true
        setResult(
            RESULT_OK,
            Intent().putExtra(EXTRA_BACKGROUNDED, true)
        )
        finish()
    }

    override fun onDestroy() {
        if (::videoView.isInitialized) {
            videoView.stopPlayback()
        }
        super.onDestroy()
    }

    private fun dp(value: Int): Int {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value.toFloat(),
            resources.displayMetrics
        ).toInt()
    }

    private fun statusBarOffset(): Int {
        val resId = resources.getIdentifier("status_bar_height", "dimen", "android")
        return if (resId > 0) resources.getDimensionPixelSize(resId) else 0
    }
}
