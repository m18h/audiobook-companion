package dev.essandoh.audiobookcompanion

import android.content.Intent
import android.os.Build
import android.view.WindowManager
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// AudioServiceActivity shares one Flutter engine with the playback service, so
// audio and its controls outlive the activity.
class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "companion/processing_boost"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                // Keep the device awake and (where supported) hold sustained
                // CPU clocks while whisper transcription runs in the
                // foreground. Cleared as soon as the queue drains.
                "start" -> {
                    runOnUiThread {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            try {
                                window.setSustainedPerformanceMode(true)
                            } catch (_: Throwable) {
                                // Not supported on this device — fine.
                            }
                        }
                    }
                    result.success(null)
                }
                "stop" -> {
                    runOnUiThread {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            try {
                                window.setSustainedPerformanceMode(false)
                            } catch (_: Throwable) {
                            }
                        }
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        // Foreground-service keepalive for the pipeline (hand-rolled; a
        // plugin's null-callback service self-stopped in testing).
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "companion/processing_service"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "start", "update" -> {
                    val intent = Intent(this, ProcessingService::class.java)
                        .putExtra(
                            ProcessingService.EXTRA_TEXT,
                            call.argument<String>("text") ?: "Processing",
                        )
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(null)
                }
                "stop" -> {
                    // stopService works from any process state (unlike a
                    // background startService) and tears down the wakelock
                    // + notification via onDestroy.
                    stopService(Intent(this, ProcessingService::class.java))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
