package com.suleman.hisaab.hisaab.capture

import android.app.Notification
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONArray
import org.json.JSONObject

object CaptureAllowlistStore {
    private const val PREFS_NAME = "hisaab_strict_allowlist"
    private const val KEY_SENDERS = "allowlisted_senders"
    private const val KEY_PACKAGES = "allowlisted_packages"
    private const val KEY_QUEUE = "pending_events_json"

    var liveSink: ((Map<String, Any?>) -> Unit)? = null

    fun normalizeSender(raw: String): String {
        val c = raw.trim().lowercase().replace(Regex("[\\s\\-]"), "")
        return when {
            c.startsWith("+92") && c.length == 13 -> "0" + c.substring(3)
            c.startsWith("92") && c.length == 12 -> "0" + c.substring(2)
            else -> c
        }
    }

    fun updateAllowlists(context: Context, senders: List<String>, packages: List<String>) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
            .putStringSet(KEY_SENDERS, senders.map { normalizeSender(it) }.toSet())
            .putStringSet(KEY_PACKAGES, packages.map { it.trim().lowercase() }.toSet())
            .apply()
    }

    fun isSenderAllowed(context: Context, sender: String?): Boolean {
        val clean = normalizeSender(sender ?: return false)
        val allowed = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getStringSet(KEY_SENDERS, emptySet()) ?: emptySet()
        return allowed.contains(clean)
    }

    fun isPackageAllowed(context: Context, pkg: String?): Boolean {
        val clean = pkg?.trim()?.lowercase() ?: return false
        val allowed = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getStringSet(KEY_PACKAGES, emptySet()) ?: emptySet()
        return allowed.contains(clean)
    }

    fun dispatchOrQueue(context: Context, event: Map<String, Any?>) {
        val sink = liveSink
        if (sink != null) {
            sink.invoke(event)
            return
        }
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val arr = JSONArray(prefs.getString(KEY_QUEUE, "[]") ?: "[]")
        arr.put(JSONObject(event))
        prefs.edit().putString(KEY_QUEUE, arr.toString()).apply()
    }

    fun drainQueuedEvents(context: Context): List<Map<String, Any?>> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_QUEUE, "[]") ?: "[]"
        prefs.edit().remove(KEY_QUEUE).apply()
        val arr = JSONArray(raw)
        val result = mutableListOf<Map<String, Any?>>()
        for (i in 0 until arr.length()) {
            val obj = arr.getJSONObject(i)
            result.add(
                mapOf(
                    "source" to obj.optString("source"),
                    "sender" to obj.optString("sender").ifEmpty { null },
                    "packageName" to obj.optString("packageName").ifEmpty { null },
                    "title" to obj.optString("title").ifEmpty { null },
                    "body" to obj.optString("body"),
                    "receivedAtMillis" to obj.optLong("receivedAtMillis"),
                )
            )
        }
        return result
    }
}

class HisaabSmsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
        val grouped = linkedMapOf<String, StringBuilder>()
        var timestamp = System.currentTimeMillis()
        for (sms in messages) {
            val sender = sms.displayOriginatingAddress ?: continue
            if (!CaptureAllowlistStore.isSenderAllowed(context, sender)) continue
            timestamp = sms.timestampMillis
            grouped.getOrPut(sender) { StringBuilder() }.append(sms.displayMessageBody ?: "")
        }
        for ((sender, body) in grouped) {
            CaptureAllowlistStore.dispatchOrQueue(
                context,
                mapOf(
                    "source" to "sms",
                    "sender" to sender,
                    "packageName" to null,
                    "title" to null,
                    "body" to body.toString(),
                    "receivedAtMillis" to timestamp,
                )
            )
        }
    }
}

class HisaabNotificationListener : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        val pkg = sbn?.packageName ?: return
        if (!CaptureAllowlistStore.isPackageAllowed(this, pkg)) return
        val extras = sbn.notification?.extras ?: return
        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString()
        val body = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?: extras.getCharSequence(Notification.EXTRA_TEXT))?.toString() ?: return
        CaptureAllowlistStore.dispatchOrQueue(
            this,
            mapOf(
                "source" to "notification",
                "sender" to null,
                "packageName" to pkg,
                "title" to title,
                "body" to body,
                "receivedAtMillis" to sbn.postTime,
            )
        )
    }
}
