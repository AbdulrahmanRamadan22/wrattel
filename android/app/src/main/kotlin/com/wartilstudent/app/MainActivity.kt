package com.wartilstudent.app

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * MainActivity
 *
 * Bridges Flutter calls to the native Android [CallKeepAliveService].
 * Channel name: "com.wartilstudent.app/keepalive"
 *
 * Methods exposed to Flutter:
 *   - "start" → starts the foreground keep-alive service
 *   - "stop"  → stops the foreground keep-alive service
 */
class MainActivity : FlutterActivity() {

    private val CHANNEL = "com.wartilstudent.app/keepalive"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> {
                    startKeepAliveService()
                    result.success(null)
                }
                "stop" -> {
                    stopKeepAliveService()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Helpers
    // ─────────────────────────────────────────────────────────────────────────

    private fun startKeepAliveService() {
        val intent = Intent(this, CallKeepAliveService::class.java).apply {
            action = CallKeepAliveService.ACTION_START
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun stopKeepAliveService() {
        val intent = Intent(this, CallKeepAliveService::class.java).apply {
            action = CallKeepAliveService.ACTION_STOP
        }
        stopService(intent)
    }
}
