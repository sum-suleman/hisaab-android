package com.suleman.hisaab.hisaab

import android.Manifest
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.suleman.hisaab.hisaab.capture.CaptureAllowlistStore
import com.suleman.hisaab.hisaab.capture.HisaabNotificationListener
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val methodChannelName = "com.suleman.hisaab/capture"
    private val eventChannelName = "com.suleman.hisaab/capture_events"
    private val mainHandler = Handler(Looper.getMainLooper())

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
                        val packages = call.argument<List<String>>("packages") ?: emptyList()
                        CaptureAllowlistStore.updateAllowlists(this, senders, packages)
                        result.success(true)
                    }
                    "drainQueuedEvents" -> {
                        result.success(CaptureAllowlistStore.drainQueuedEvents(this))
                    }
                    "getCapturePermissions" -> {
                        val smsGranted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.RECEIVE_SMS
                        ) == PackageManager.PERMISSION_GRANTED
                        val flat = Settings.Secure.getString(
                            contentResolver,
                            "enabled_notification_listeners"
                        ) ?: ""
                        val listenerComp = ComponentName(
                            this,
                            HisaabNotificationListener::class.java
                        ).flattenToString()
                        result.success(
                            mapOf(
                                "smsGranted" to smsGranted,
                                "notificationListenerEnabled" to flat.contains(listenerComp),
                            )
                        )
                    }
                    "requestSmsPermission" -> {
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.RECEIVE_SMS),
                            1042
                        )
                        result.success(true)
                    }
                    "openNotificationListenerSettings" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
