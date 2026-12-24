package com.furkan.task_flow

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/**
 * What the ongoing timer notification shows. Dart builds it (it owns the
 * strings and the data); Kotlin keeps the last one so the alarms and the boot
 * receiver can rebuild the notification with no Dart running.
 */
data class TimerSpec(
    val sessionId: String,
    val title: String,
    val text: String,
    val running: Boolean,
    /** Running: the instant the planned time is used up. */
    val endAtMs: Long,
    val plannedMs: Long,
    /** Worked time when the spec was made (paused: the frozen value). */
    val elapsedMs: Long,
    val pausedText: String,
    val overtimeText: String,
    val actionPause: String,
    val actionResume: String,
    val actionFinish: String,
    val actionPlus5: String,
    val timeUpTitle: String,
    val timeUpText: String,
    val alertSound: Boolean,
    val alertVibrate: Boolean,
    val chimeText: String,
    val chimes: List<Long>,
    val dndFilter: Int,
    val liveUpdate: Boolean = true,
    /** `task:<id>` or `routine:<id>`: the widget row it runs on; empty when free. */
    val targetKey: String = "",
) {
    /** Time left at [now]; below zero in overtime. */
    fun leftAt(now: Long): Long = if (running) endAtMs - now else plannedMs - elapsedMs

    fun toJson(): String = JSONObject().apply {
        put("sessionId", sessionId)
        put("title", title)
        put("text", text)
        put("running", running)
        put("endAtMs", endAtMs)
        put("plannedMs", plannedMs)
        put("elapsedMs", elapsedMs)
        put("pausedText", pausedText)
        put("overtimeText", overtimeText)
        put("actionPause", actionPause)
        put("actionResume", actionResume)
        put("actionFinish", actionFinish)
        put("actionPlus5", actionPlus5)
        put("timeUpTitle", timeUpTitle)
        put("timeUpText", timeUpText)
        put("alertSound", alertSound)
        put("alertVibrate", alertVibrate)
        put("chimeText", chimeText)
        put("chimes", JSONArray(chimes))
        put("dndFilter", dndFilter)
        put("liveUpdate", liveUpdate)
        put("targetKey", targetKey)
    }.toString()

    companion object {
        private const val PREFS = "timer_notification"
        private const val KEY = "spec"

        fun fromJson(text: String): TimerSpec {
            val o = JSONObject(text)
            val chimes = o.getJSONArray("chimes")
            return TimerSpec(
                sessionId = o.getString("sessionId"),
                title = o.getString("title"),
                text = o.getString("text"),
                running = o.getBoolean("running"),
                endAtMs = o.getLong("endAtMs"),
                plannedMs = o.getLong("plannedMs"),
                elapsedMs = o.getLong("elapsedMs"),
                pausedText = o.getString("pausedText"),
                overtimeText = o.getString("overtimeText"),
                actionPause = o.getString("actionPause"),
                actionResume = o.getString("actionResume"),
                actionFinish = o.getString("actionFinish"),
                actionPlus5 = o.getString("actionPlus5"),
                timeUpTitle = o.getString("timeUpTitle"),
                timeUpText = o.getString("timeUpText"),
                alertSound = o.getBoolean("alertSound"),
                alertVibrate = o.getBoolean("alertVibrate"),
                chimeText = o.getString("chimeText"),
                chimes = List(chimes.length()) { chimes.getLong(it) },
                dndFilter = o.optInt("dndFilter", 0),
                liveUpdate = o.optBoolean("liveUpdate", true),
                targetKey = o.optString("targetKey"),
            )
        }

        fun fromMap(m: Map<*, *>): TimerSpec = TimerSpec(
            sessionId = m["sessionId"] as String,
            title = m["title"] as String,
            text = m["text"] as String,
            running = m["running"] as Boolean,
            endAtMs = (m["endAtMs"] as Number).toLong(),
            plannedMs = (m["plannedMs"] as Number).toLong(),
            elapsedMs = (m["elapsedMs"] as Number).toLong(),
            pausedText = m["pausedText"] as String,
            overtimeText = m["overtimeText"] as String,
            actionPause = m["actionPause"] as String,
            actionResume = m["actionResume"] as String,
            actionFinish = m["actionFinish"] as String,
            actionPlus5 = m["actionPlus5"] as String,
            timeUpTitle = m["timeUpTitle"] as String,
            timeUpText = m["timeUpText"] as String,
            alertSound = m["alertSound"] as Boolean,
            alertVibrate = m["alertVibrate"] as Boolean,
            chimeText = m["chimeText"] as String,
            chimes = (m["chimes"] as List<*>).map { (it as Number).toLong() },
            dndFilter = (m["dndFilter"] as? Number)?.toInt() ?: 0,
            liveUpdate = m["liveUpdate"] as? Boolean ?: true,
            targetKey = m["targetKey"] as? String ?: "",
        )

        /**
         * What the widgets show from the tap on ▶ until Dart has made the
         * session: it has no id yet and is never stored or posted.
         */
        fun starting(job: WidgetJob, today: WidgetSnapshot, at: Long) = TimerSpec(
            sessionId = "",
            title = job.title,
            text = job.detail,
            running = true,
            endAtMs = at + job.plannedMs - job.elapsedMs,
            plannedMs = job.plannedMs,
            elapsedMs = job.elapsedMs,
            pausedText = today.text("paused"),
            overtimeText = "",
            actionPause = today.text("pause"),
            actionResume = today.text("resume"),
            actionFinish = today.text("finishAction"),
            actionPlus5 = "",
            timeUpTitle = "",
            timeUpText = "",
            alertSound = false,
            alertVibrate = false,
            chimeText = "",
            chimes = emptyList(),
            dndFilter = 0,
            targetKey = job.key,
        )

        fun save(context: Context, spec: TimerSpec) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit().putString(KEY, spec.toJson()).apply()
        }

        fun clear(context: Context) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit().remove(KEY).apply()
        }

        fun load(context: Context): TimerSpec? {
            val text = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getString(KEY, null) ?: return null
            return try {
                fromJson(text)
            } catch (e: Exception) {
                null
            }
        }
    }
}
