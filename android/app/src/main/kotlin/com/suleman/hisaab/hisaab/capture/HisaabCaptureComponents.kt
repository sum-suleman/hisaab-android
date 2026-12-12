package com.suleman.hisaab.hisaab.capture

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

object CaptureAllowlistStore {
    private const val PREFS_NAME = "hisaab_native_capture_prefs"
    private const val KEY_SENDERS = "allowlisted_senders"
    private const val KEY_QUEUE = "pending_events_json"
    private const val KEY_SMART_DETECT = "smart_financial_auto_detect"
    private const val KEY_SEEN_SMS_IDS = "seen_sms_ids"
    private const val KEY_LAST_SYNC = "last_sms_sync_timestamp"
    private const val KEY_LOG = "recent_capture_log"
    private const val KEY_SMS_ENABLED = "sms_capture_enabled"

    private val queueLock = Any()

    var liveSink: ((Map<String, Any?>) -> Unit)? = null

    fun normalizeSender(raw: String): String {
        val c = raw.trim().lowercase().replace(Regex("[\\s\\-_]"), "")
        return when {
            c.startsWith("+92") && c.length == 13 -> "0" + c.substring(3)
            c.startsWith("92") && c.length == 12 -> "0" + c.substring(2)
            else -> c
        }
    }

    fun updateAllowlists(
        context: Context,
        senders: List<String>,
        smartDetect: Boolean = true,
        smsEnabled: Boolean = true,
    ) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
            .putStringSet(KEY_SENDERS, senders.map { normalizeSender(it) }.filter { it.isNotEmpty() }.toSet())
            .putBoolean(KEY_SMART_DETECT, smartDetect)
            .putBoolean(KEY_SMS_ENABLED, smsEnabled)
            .commit()
    }

    fun isSenderAllowed(context: Context, sender: String?): Boolean {
        val clean = normalizeSender(sender ?: return false)
        if (clean.isEmpty()) return false
        val allowed = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getStringSet(KEY_SENDERS, emptySet()) ?: emptySet()
        for (entry in allowed) {
            if (entry.isEmpty()) continue
            if (clean == entry) return true
            val hasLetters = entry.any { it.isLetter() }
            if (hasLetters && entry.length >= 3 && (clean.contains(entry) || entry.contains(clean))) {
                return true
            }
        }
        return false
    }

    fun isSmartDetectionEnabled(context: Context): Boolean =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).getBoolean(KEY_SMART_DETECT, true)

    fun setSmartDetection(context: Context, enabled: Boolean) {
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).edit()
            .putBoolean(KEY_SMART_DETECT, enabled)
            .commit()
    }

    fun isFinancialSender(context: Context, sender: String?): Boolean {
        if (!context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE).getBoolean(KEY_SMS_ENABLED, true)) {
            return false
        }
        if (isSenderAllowed(context, sender)) return true
        if (!isSmartDetectionEnabled(context)) return false
        val clean = normalizeSender(sender ?: return false)
        val known = listOf(
            "8079", "80040", "4250", "8425", "8257", "6222", "8222", "8287", "9080", "8025",
            "8870", "9779", "8756", "9181", "8558", "3737",
            "meezanbank", "meezan", "raqami", "mashreq", "mashreqbank",
            "hbl", "ubl", "mcb", "alfalah", "alliedbank", "abl", "askaribank",
            "faysalbank", "bankislami", "jazzcash", "easypaisa",
        )
        return known.any { clean == it || (it.any { ch -> ch.isLetter() } && (clean.contains(it) || it.contains(clean))) }
    }

    fun isFinancialText(context: Context, text: String): Boolean {
        return isSmartDetectionEnabled(context) && looksFinancialText(text)
    }

    fun looksFinancialText(text: String): Boolean {
        val financial = Regex("(?i)(?:rs\\.?|pkr)\\s*[0-9]|\\b(?:debited|credited|transferred|received|raast|ibft|purchase|withdrawn|payment)\\b")
        val noise = Regex("(?i)\\b(?:otp|one.time.password|verification code|loan offer|instant loan)\\b")
        return financial.containsMatchIn(text) && !noise.containsMatchIn(text)
    }

    fun dispatchOrQueue(context: Context, event: Map<String, Any?>) {
        val eventId = UUID.randomUUID().toString()
        val persistedEvent = HashMap<String, Any?>(event).apply { put("eventId", eventId) }
        recordLog(context, persistedEvent, "Queued")
        synchronized(queueLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val arr = try {
                JSONArray(prefs.getString(KEY_QUEUE, "[]") ?: "[]")
            } catch (_: Exception) {
                JSONArray()
            }
            arr.put(JSONObject(persistedEvent))
            prefs.edit().putString(KEY_QUEUE, arr.toString()).commit()
        }

        val sink = liveSink
        if (sink != null) {
            try {
                sink.invoke(persistedEvent)
            } catch (_: Exception) {
                // Remains safely in SharedPreferences queue for next drain.
            }
        }
    }

    fun recordLog(context: Context, event: Map<String, Any?>, status: String) {
        synchronized(queueLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val array = try { JSONArray(prefs.getString(KEY_LOG, "[]") ?: "[]") } catch (_: Exception) { JSONArray() }
            val row = JSONObject()
            event.forEach { (key, value) -> row.put(key, value) }
            row.put("status", status)
            val next = JSONArray()
            for (i in maxOf(0, array.length() - 14) until array.length()) next.put(array.getJSONObject(i))
            next.put(row)
            prefs.edit().putString(KEY_LOG, next.toString()).commit()
        }
    }

    fun updateCaptureStatus(context: Context, eventId: String, status: String) {
        synchronized(queueLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val array = try { JSONArray(prefs.getString(KEY_LOG, "[]") ?: "[]") } catch (_: Exception) { JSONArray() }
            for (i in 0 until array.length()) {
                val row = array.optJSONObject(i) ?: continue
                if (row.optString("eventId") == eventId) row.put("status", status)
            }
            prefs.edit().putString(KEY_LOG, array.toString()).commit()
        }
    }

    fun diagnostics(context: Context): Map<String, Any?> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val queue = try { JSONArray(prefs.getString(KEY_QUEUE, "[]") ?: "[]").length() } catch (_: Exception) { 0 }
        val log = try { JSONArray(prefs.getString(KEY_LOG, "[]") ?: "[]") } catch (_: Exception) { JSONArray() }
        return mapOf(
            "queuedCount" to queue,
            "lastSyncTimestamp" to prefs.getLong(KEY_LAST_SYNC, 0L),
            "smartFinancialAutoDetect" to prefs.getBoolean(KEY_SMART_DETECT, true),
            "recentLog" to (0 until log.length()).map { log.getJSONObject(it).toString() },
        )
    }

    fun scanRecentSmsInbox(
        context: Context,
        sinceEpochMs: Long,
        allowedSenders: List<String>,
        scanAllIfUnmatched: Boolean,
    ): Map<String, Any?> {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean(KEY_SMS_ENABLED, true)) {
            return mapOf("scanned" to 0, "queued" to 0, "lastSyncTimestamp" to prefs.getLong(KEY_LAST_SYNC, 0L))
        }
        val seen = prefs.getStringSet(KEY_SEEN_SMS_IDS, emptySet())?.toMutableSet() ?: mutableSetOf()
        val cutoff = if (sinceEpochMs > 0) sinceEpochMs else System.currentTimeMillis() - 14L * 24 * 60 * 60 * 1000
        var scanned = 0
        var queued = 0
        val uri = Telephony.Sms.Inbox.CONTENT_URI
        val projection = arrayOf(Telephony.Sms._ID, Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE)
        context.contentResolver.query(
            uri,
            projection,
            "${Telephony.Sms.DATE} >= ?",
            arrayOf(cutoff.toString()),
            "${Telephony.Sms.DATE} ASC",
        )?.use { cursor ->
            val idCol = cursor.getColumnIndexOrThrow(Telephony.Sms._ID)
            val addressCol = cursor.getColumnIndexOrThrow(Telephony.Sms.ADDRESS)
            val bodyCol = cursor.getColumnIndexOrThrow(Telephony.Sms.BODY)
            val dateCol = cursor.getColumnIndexOrThrow(Telephony.Sms.DATE)
            while (cursor.moveToNext()) {
                scanned++
                val id = cursor.getString(idCol) ?: continue
                if (id in seen) continue
                val sender = cursor.getString(addressCol)
                val body = cursor.getString(bodyCol) ?: ""
                val explicit = isSenderAllowed(context, sender) ||
                    allowedSenders.any { normalizeSender(it) == normalizeSender(sender ?: "") }
                val allowed = explicit || (scanAllIfUnmatched && isFinancialText(context, body))
                if (allowed) {
                    dispatchOrQueue(
                        context,
                        mapOf(
                            "source" to "sms",
                            "sender" to sender,
                            "packageName" to null,
                            "title" to null,
                            "body" to body,
                            "receivedAtMillis" to cursor.getLong(dateCol),
                            "nativeSmsId" to id,
                        ),
                    )
                    queued++
                } else if (looksFinancialText(body)) {
                    recordLog(
                        context,
                        mapOf(
                            "source" to "sms",
                            "sender" to sender,
                            "body" to body,
                            "receivedAtMillis" to cursor.getLong(dateCol),
                        ),
                        "Filtered by Allowlist",
                    )
                }
                seen.add(id)
            }
        }
        val boundedSeen = seen.toList().takeLast(5000).toSet()
        val now = System.currentTimeMillis()
        prefs.edit().putStringSet(KEY_SEEN_SMS_IDS, boundedSeen).putLong(KEY_LAST_SYNC, now).commit()
        return mapOf("scanned" to scanned, "queued" to queued, "lastSyncTimestamp" to now)
    }

    fun drainQueuedEvents(context: Context): List<Map<String, Any?>> {
        synchronized(queueLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val raw = prefs.getString(KEY_QUEUE, "[]") ?: "[]"
            val arr = try {
                JSONArray(raw)
            } catch (_: Exception) {
                JSONArray()
            }
            val result = mutableListOf<Map<String, Any?>>()
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                if (obj.optString("source").lowercase() != "sms") continue
                result.add(
                    mapOf(
                        "eventId" to obj.optString("eventId").ifEmpty { null },
                        "source" to "sms",
                        "sender" to obj.optString("sender").ifEmpty { null },
                        "packageName" to null,
                        "title" to null,
                        "body" to obj.optString("body"),
                        "receivedAtMillis" to obj.optLong("receivedAtMillis"),
                        "nativeSmsId" to obj.optString("nativeSmsId").ifEmpty { null },
                    )
                )
            }
            return result
        }
    }

    fun acknowledgeEvents(context: Context, eventIds: List<String>) {
        if (eventIds.isEmpty()) return
        val idSet = eventIds.toSet()
        synchronized(queueLock) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val raw = prefs.getString(KEY_QUEUE, "[]") ?: "[]"
            val arr = try {
                JSONArray(raw)
            } catch (_: Exception) {
                JSONArray()
            }
            val remaining = JSONArray()
            for (i in 0 until arr.length()) {
                val obj = arr.optJSONObject(i) ?: continue
                val id = obj.optString("eventId")
                if (id.isEmpty() || !idSet.contains(id)) {
                    remaining.put(obj)
                }
            }
            prefs.edit().putString(KEY_QUEUE, remaining.toString()).commit()
        }
    }
}

class HisaabSmsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
        val grouped = linkedMapOf<String, StringBuilder>()
        val timestamps = linkedMapOf<String, Long>()
        for (sms in messages) {
            val sender = sms.displayOriginatingAddress ?: sms.originatingAddress ?: continue
            val partBody = sms.displayMessageBody ?: sms.messageBody ?: ""
            val acceptedSender = CaptureAllowlistStore.isFinancialSender(context, sender)
            val looksFinancialAlert = CaptureAllowlistStore.looksFinancialText(partBody)
            val smartFinancialAlert = CaptureAllowlistStore.isSmartDetectionEnabled(context) && looksFinancialAlert
            if (!acceptedSender && !smartFinancialAlert) continue
            if (!acceptedSender && looksFinancialAlert && !CaptureAllowlistStore.isSmartDetectionEnabled(context)) {
                CaptureAllowlistStore.recordLog(
                    context,
                    mapOf("source" to "sms", "sender" to sender, "body" to partBody, "receivedAtMillis" to sms.timestampMillis),
                    "Filtered by Allowlist",
                )
                continue
            }
            grouped.getOrPut(sender) { StringBuilder() }.append(partBody)
            timestamps.putIfAbsent(sender, sms.timestampMillis)
        }
        for ((sender, body) in grouped) {
            val fullBody = body.toString().trim()
            if (fullBody.isEmpty()) continue
            CaptureAllowlistStore.dispatchOrQueue(
                context,
                mapOf(
                    "source" to "sms",
                    "sender" to sender,
                    "packageName" to null,
                    "title" to null,
                    "body" to fullBody,
                    "receivedAtMillis" to (timestamps[sender] ?: System.currentTimeMillis()),
                ),
            )
        }
    }
}
