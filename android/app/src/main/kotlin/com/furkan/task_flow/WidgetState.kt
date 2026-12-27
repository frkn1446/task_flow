package com.furkan.task_flow

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/** One open routine or task of today (`WidgetJob` in widget_port.dart). */
data class WidgetJob(
    /** `task:<id>` or `routine:<id>`. */
    val key: String,
    val title: String,
    val detail: String,
    /** Minutes left; 0 without an estimate and while its timer runs. */
    val leftMin: Int,
    val overdue: Boolean,
    val plannedMs: Long,
    val elapsedMs: Long,
) {
    val kind get() = key.substringBefore(':')
    val id get() = key.substringAfter(':')

    companion object {
        fun from(o: JSONObject) = WidgetJob(
            key = o.getString("key"),
            title = o.getString("title"),
            detail = o.optString("detail"),
            leftMin = o.optInt("leftMin"),
            overdue = o.optBoolean("overdue"),
            plannedMs = o.optLong("plannedMs"),
            elapsedMs = o.optLong("elapsedMs"),
        )
    }
}

/**
 * What Dart knows about today: facts that stay true while the clock moves on
 * (`WidgetSnapshot` in widget_port.dart, where each rule is tested). It is
 * kept in SharedPreferences, so the widgets are right with the app closed.
 */
data class WidgetSnapshot(
    val jobs: List<WidgetJob>,
    val next: WidgetJob?,
    val restMin: Int,
    val runEndAt: Long,
    val tightAt: Long,
    val overdueElsewhere: Boolean,
    val dayEndsAt: Long,
    val clock12: Boolean,
    val texts: Map<String, String>,
) {
    fun text(key: String) = texts[key] ?: ""

    fun remainingAt(now: Long): Int {
        val left = runEndAt - now
        return restMin + if (left <= 0) 0 else ((left + MINUTE - 1) / MINUTE).toInt()
    }

    /** When everything is done while the timer runs; it stands still. */
    fun runningFinish(): Long = (runEndAt + MINUTE - 1) / MINUTE * MINUTE + restMin * MINUTE

    /** The open work no longer fits today: only then the time line is red. */
    fun tooFullAt(now: Long): Boolean = tightAt in 1..now

    fun statusAt(now: Long): String = when {
        overdueElsewhere || jobs.any { it.overdue } -> "tight"
        tooFullAt(now) -> "tight"
        jobs.isEmpty() -> "done"
        else -> "open"
    }

    companion object {
        const val MINUTE = 60_000L
        private const val PREFS = "widgets"

        /** The first version of the snapshot had another form under "snapshot". */
        private const val KEY = "snapshot2"

        private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        fun from(json: String): WidgetSnapshot {
            val o = JSONObject(json)
            val jobs: JSONArray = o.getJSONArray("jobs")
            val texts = o.getJSONObject("texts")
            return WidgetSnapshot(
                jobs = List(jobs.length()) { WidgetJob.from(jobs.getJSONObject(it)) },
                next = o.optJSONObject("next")?.let { WidgetJob.from(it) },
                restMin = o.getInt("restMin"),
                runEndAt = o.getLong("runEndAt"),
                tightAt = o.getLong("tightAt"),
                overdueElsewhere = o.getBoolean("overdueElsewhere"),
                dayEndsAt = o.getLong("dayEndsAt"),
                clock12 = o.getBoolean("clock12"),
                texts = texts.keys().asSequence().associateWith { texts.getString(it) },
            )
        }

        /** Stores [json] after reading it once: a broken one is refused. */
        fun save(c: Context, json: String) {
            from(json)
            prefs(c).edit().putString(KEY, json).remove("snapshot").apply()
        }

        fun stored(c: Context): String? = prefs(c).getString(KEY, null)

        fun load(c: Context): WidgetSnapshot? = stored(c)?.let {
            try {
                from(it)
            } catch (e: Exception) {
                android.util.Log.w("task_flow", "Unreadable widget snapshot", e)
                null
            }
        }
    }
}

/** What every surface shows at a moment: the running timer and today. */
data class SurfaceView(val timer: TimerSpec?, val today: WidgetSnapshot?) {
    /** The rows under the timer: the job it runs on stands above them. */
    val rows: List<WidgetJob>
        get() = today?.jobs?.filter { it.key != timer?.targetKey } ?: emptyList()

    /** What "Şimdi" offers while no timer is open. */
    val upNext: WidgetJob? get() = today?.jobs?.firstOrNull() ?: today?.next

    fun find(key: String): WidgetJob? =
        today?.jobs?.firstOrNull { it.key == key } ?: today?.next?.takeIf { it.key == key }
}

/** One tap outside the app on its way into the database. */
class SurfaceJob(
    val surface: String,
    val action: String,
    val args: List<String>,
    /** When it was tapped. */
    val at: Long,
    /** `plus5`: the plan it was tapped on, so it never counts twice. */
    private val plannedMs: Long = 0,
) {
    /**
     * [view] after this tap, or `null` when the tap changes nothing there:
     * it was a second tap, or the database already holds its result.
     */
    fun applyTo(view: SurfaceView): SurfaceView? {
        val t = view.timer
        val id = args.firstOrNull() ?: ""
        // A timer drawn before it had an id is meant by a blank one.
        val mine = t != null && (t.sessionId == id || id.isEmpty() || t.sessionId.isEmpty())
        return when (action) {
            "pause" -> if (mine && t!!.running) paused(view) else null
            "resume" -> if (mine && !t!!.running) resumed(view) else null
            "plus5" -> if (mine && t!!.plannedMs == plannedMs) {
                view.copy(
                    timer = t.copy(plannedMs = t.plannedMs + FIVE, endAtMs = t.endAtMs + FIVE),
                )
            } else {
                null
            }
            "finish" -> if (mine) without(view, t!!.targetKey).copy(timer = null) else null
            "start" -> started(view, args.joinToString(":"))
            "complete" -> {
                val key = args.joinToString(":")
                when {
                    view.today?.jobs?.none { it.key == key } ?: true -> null
                    t?.targetKey == key -> without(view, key).copy(timer = null)
                    else -> without(view, key)
                }
            }
            else -> null
        }
    }

    private fun paused(view: SurfaceView): SurfaceView {
        val t = view.timer!!
        val worked = (t.plannedMs - (t.endAtMs - at)).coerceAtLeast(0)
        val today = view.today ?: return view.copy(timer = t.copy(running = false, elapsedMs = worked))
        val left = today.remainingAt(at) - today.restMin
        return SurfaceView(
            t.copy(running = false, elapsedMs = worked),
            today.copy(
                jobs = today.jobs.map {
                    if (it.key == t.targetKey) it.copy(leftMin = left, elapsedMs = worked) else it
                },
                restMin = today.restMin + left,
                runEndAt = 0,
            ),
        )
    }

    private fun resumed(view: SurfaceView): SurfaceView {
        val t = view.timer!!
        return SurfaceView(
            t.copy(running = true, endAtMs = at + t.plannedMs - t.elapsedMs),
            view.today?.let { running(it, t.targetKey) },
        )
    }

    /** [today] once the job [key] is being worked on. */
    private fun running(today: WidgetSnapshot, key: String): WidgetSnapshot {
        val left = today.jobs.firstOrNull { it.key == key }?.leftMin ?: 0
        if (left == 0) return today
        return today.copy(
            jobs = today.jobs.map { if (it.key == key) it.copy(leftMin = 0) else it },
            restMin = today.restMin - left,
            runEndAt = at + left * WidgetSnapshot.MINUTE,
        )
    }

    private fun started(view: SurfaceView, key: String): SurfaceView? {
        val t = view.timer
        if (t != null && t.targetKey == key) return if (t.running) null else resumed(view)
        val job = view.find(key) ?: return null
        // One timer runs at a time: the other one is put on hold.
        val before = if (t?.running == true) paused(view) else view
        val today = before.today!!
        return SurfaceView(TimerSpec.starting(job, today, at), running(today, key))
    }

    /** [view] once the job [key] is closed. */
    private fun without(view: SurfaceView, key: String): SurfaceView {
        val today = view.today ?: return view
        val job = today.jobs.firstOrNull { it.key == key } ?: return view
        val ran = view.timer?.running == true && view.timer.targetKey == key
        return view.copy(
            today = today.copy(
                jobs = today.jobs - job,
                restMin = today.restMin - job.leftMin,
                runEndAt = if (ran) 0 else today.runEndAt,
            ),
        )
    }

    private companion object {
        const val FIVE = 5 * WidgetSnapshot.MINUTE
    }
}
