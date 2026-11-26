package com.fluxegy.nizam

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Records and plays diary voice notes with the platform MediaRecorder and
 * MediaPlayer, over the "nizam/voice" channel (see lib/core/platform).
 */
class VoiceBridge(private val activity: Activity, messenger: BinaryMessenger) {
    private var recorder: MediaRecorder? = null
    private var player: MediaPlayer? = null
    private var pendingPermission: MethodChannel.Result? = null

    init {
        MethodChannel(messenger, "nizam/voice").setMethodCallHandler { call, result ->
            when (call.method) {
                "requestPermission" -> requestPermission(result)
                "start" -> result.success(start(call.argument<String>("path")))
                "stop" -> result.success(stop())
                "play" -> result.success(play(call.argument<String>("path")))
                "stopPlay" -> {
                    stopPlay()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun hasPermission() =
        activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
            PackageManager.PERMISSION_GRANTED

    private fun requestPermission(result: MethodChannel.Result) {
        if (hasPermission()) {
            result.success(true)
            return
        }
        pendingPermission?.success(false)
        pendingPermission = result
        activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), REQUEST)
    }

    /** Returns true when the request code was ours. */
    fun onRequestPermissionsResult(requestCode: Int): Boolean {
        if (requestCode != REQUEST) return false
        pendingPermission?.success(hasPermission())
        pendingPermission = null
        return true
    }

    private fun start(path: String?): Boolean {
        if (path == null || !hasPermission()) return false
        stop()
        stopPlay()
        return try {
            @Suppress("DEPRECATION")
            val r = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                MediaRecorder(activity)
            } else {
                MediaRecorder()
            }
            r.setAudioSource(MediaRecorder.AudioSource.MIC)
            r.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            r.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            r.setAudioEncodingBitRate(64000)
            r.setAudioSamplingRate(44100)
            r.setOutputFile(path)
            r.prepare()
            r.start()
            recorder = r
            true
        } catch (e: Exception) {
            recorder = null
            false
        }
    }

    private fun stop(): Boolean {
        val r = recorder ?: return false
        recorder = null
        return try {
            r.stop()
            r.release()
            true
        } catch (e: Exception) {
            try {
                r.release()
            } catch (_: Exception) {
            }
            false
        }
    }

    private fun play(path: String?): Boolean {
        if (path == null) return false
        stopPlay()
        return try {
            val p = MediaPlayer()
            p.setDataSource(path)
            p.setOnCompletionListener { stopPlay() }
            p.prepare()
            p.start()
            player = p
            true
        } catch (e: Exception) {
            player = null
            false
        }
    }

    private fun stopPlay() {
        player?.let {
            try {
                it.stop()
            } catch (_: Exception) {
            }
            it.release()
        }
        player = null
    }

    fun dispose() {
        stop()
        stopPlay()
    }

    private companion object {
        const val REQUEST = 4202
    }
}
