package com.suleman.hisaab.hisaab

import android.Manifest
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.suleman.hisaab.hisaab.capture.CaptureAllowlistStore
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val methodChannelName = "com.suleman.hisaab/capture"
    private val eventChannelName = "com.suleman.hisaab/capture_events"
    private val smsPermissionRequestCode = 1042
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingSmsResult: MethodChannel.Result? = null

    private fun isSmsPermissionGranted(): Boolean {
        val receiveGranted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.RECEIVE_SMS
        ) == PackageManager.PERMISSION_GRANTED
        val readGranted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.READ_SMS
        ) == PackageManager.PERMISSION_GRANTED
        return receiveGranted && readGranted
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, eventChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    CaptureAllowlistStore.liveSink = { payload ->
                        mainHandler.post { events?.success(payload) }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    CaptureAllowlistStore.liveSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "syncAllowlists" -> {
                        val senders = call.argument<List<String>>("senders") ?: emptyList()
                        val smartDetect = call.argument<Boolean>("smartFinancialAutoDetect") ?: true
                        val smsEnabled = call.argument<Boolean>("smsCaptureEnabled") ?: true
                        CaptureAllowlistStore.updateAllowlists(this, senders, smartDetect, smsEnabled)
                        result.success(true)
                    }
                    "drainQueuedEvents", "getQueuedEvents" -> {
                        result.success(CaptureAllowlistStore.drainQueuedEvents(this))
                    }
                    "getCaptureDiagnostics" -> result.success(CaptureAllowlistStore.diagnostics(this))
                    "updateCaptureStatus" -> {
                        CaptureAllowlistStore.updateCaptureStatus(
                            this,
                            call.argument<String>("eventId") ?: "",
                            call.argument<String>("status") ?: "Ignored",
                        )
                        result.success(true)
                    }
                    "setSmartFinancialAutoDetect" -> {
                        CaptureAllowlistStore.setSmartDetection(this, call.argument<Boolean>("enabled") ?: true)
                        result.success(true)
                    }
                    "scanRecentSmsInbox" -> {
                        if (!isSmsPermissionGranted()) {
                            result.error("SMS_PERMISSION_DENIED", "SMS inbox permission is required", null)
                        } else {
                            val since = call.argument<Number>("sinceEpochMs")?.toLong() ?: 0L
                            val senders = call.argument<List<String>>("allowedSenders") ?: emptyList()
                            result.success(
                                CaptureAllowlistStore.scanRecentSmsInbox(
                                    this,
                                    since,
                                    senders,
                                    call.argument<Boolean>("scanAllIfUnmatched") ?: true
                                )
                            )
                        }
                    }
                    "acknowledgeEvents" -> {
                        val ids = call.argument<List<String>>("ids") ?: emptyList()
                        CaptureAllowlistStore.acknowledgeEvents(this, ids)
                        result.success(true)
                    }
                    "getCapturePermissions" -> {
                        result.success(
                            mapOf(
                                "smsGranted" to isSmsPermissionGranted(),
                            )
                        )
                    }
                    "requestSmsPermission" -> {
                        if (isSmsPermissionGranted()) {
                            result.success(true)
                        } else {
                            pendingSmsResult?.success(false)
                            pendingSmsResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(
                                    Manifest.permission.RECEIVE_SMS,
                                    Manifest.permission.READ_SMS,
                                ),
                                smsPermissionRequestCode
                            )
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == smsPermissionRequestCode) {
            val pending = pendingSmsResult
            pendingSmsResult = null
            pending?.success(isSmsPermissionGranted())
        }
    }
}
