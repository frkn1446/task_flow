package com.furkan.task_flow

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle

/**
 * The ongoing timer notification, its alarms and the Android 16 Live Update
 * (ROADMAP 1.8.4, 1.8.5, 1.8.6; DECISIONS §8).
 *
 * The notification is one function of a [TimerSpec] and the clock:
 * counting down to `endAtMs`, then counting up from it (overtime). Alarms
 * flip it at `endAtMs`, post the "time is up" alert and the reminder chimes;
 * they use exact alarms (USE_EXACT_ALARM) so they fire with the app closed.
 */
object TimerNotifications {
    const val ONGOING_ID = 1
    const val ALERT_ID = 2
    const val CHIME_ID = 3
    private const val CODE_END = 10
    private const val CODE_CHIME = 100
    private const val MAX_CHIMES = 12
    private const val CH_TIMER = "timer"
    private const val CH_CHIME = "chime"
    private const val EXTRA_REQUEST_PROMOTED = "android.requestPromotedOngoing"
    const val ACTION_PAUSE = "pause"
    const val ACTION_RESUME = "resume"
    const val ACTION_FINISH = "finish"
    const val ACTION_PLUS5 = "plus5"

    private fun manager(c: Context) = c.getSystemService(NotificationManager::class.java)

    fun liveUpdateSupported(c: Context): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA &&
            manager(c).canPostPromotedNotifications()

    private fun alertChannel(sound: Boolean, vibrate: Boolean) =
        "timer_alert_${if (sound) "s" else "x"}${if (vibrate) "v" else "x"}"

    private fun ensureChannels(c: Context) {
        val m = manager(c)
        m.createNotificationChannel(
            NotificationChannel(CH_TIMER, "Zamanlayıcı", NotificationManager.IMPORTANCE_LOW).apply {
                setShowBadge(false)
            },
        )
        m.createNotificationChannel(
            NotificationChannel(CH_CHIME, "Hatırlatma çanı", NotificationManager.IMPORTANCE_DEFAULT).apply {
                enableVibration(false)
                setShowBadge(false)
            },
        )
        for (sound in listOf(true, false)) for (vibrate in listOf(true, false)) {
            val channel = NotificationChannel(
                alertChannel(sound, vibrate),
                "Süre doldu",
                NotificationManager.IMPORTANCE_HIGH,
            )
            if (!sound) channel.setSound(null, null)
            channel.enableVibration(vibrate)
            channel.setShowBadge(false)
            m.createNotificationChannel(channel)
        }
    }

    private fun actionIntent(c: Context, action: String, spec: TimerSpec): PendingIntent =
        SurfaceActions.pending(c, "notification", action, spec.sessionId)

    /** "Tez · Duraklatıldı"; only the state for a job without a project. */
    private fun line(spec: TimerSpec, state: String) =
        listOf(spec.text, state).filter { it.isNotEmpty() }.joinToString(" · ")

    private fun openIntent(c: Context): PendingIntent =
        PendingIntent.getActivity(
            c,
            0,
            Intent(Intent.ACTION_VIEW, Uri.parse("taskflow://timer"))
                .setClass(c, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    /** Posts (or updates) the ongoing notification and re-arms the alarms. */
    fun show(c: Context, spec: TimerSpec, persist: Boolean = true): Map<String, Any?> {
        if (persist) {
            TimerSpec.save(c, spec)
            SurfaceActions.redraw(c)
        }
        ensureChannels(c)
        val now = System.currentTimeMillis()
        val live = spec.liveUpdate && liveUpdateSupported(c)
        val overtime = spec.running && now >= spec.endAtMs
        val builder = Notification.Builder(c, CH_TIMER)
            .setSmallIcon(R.drawable.ic_stat_timer)
            .setContentTitle(spec.title)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(openIntent(c))
            .setCategory(Notification.CATEGORY_PROGRESS)
            .addAction(
                Notification.Action.Builder(
                    null,
                    if (spec.running) spec.actionPause else spec.actionResume,
                    actionIntent(c, if (spec.running) ACTION_PAUSE else ACTION_RESUME, spec),
                ).build(),
            )
            .addAction(
                Notification.Action.Builder(null, spec.actionFinish, actionIntent(c, ACTION_FINISH, spec)).build(),
            )
            .addAction(
                Notification.Action.Builder(null, spec.actionPlus5, actionIntent(c, ACTION_PLUS5, spec)).build(),
            )
        if (spec.running) {
            builder
                .setContentText(if (overtime) line(spec, spec.overtimeText) else spec.text)
                .setShowWhen(true)
                .setWhen(spec.endAtMs)
                .setUsesChronometer(true)
                .setChronometerCountDown(!overtime)
        } else {
            builder.setContentText(line(spec, spec.pausedText)).setShowWhen(false)
        }
        val max = spec.plannedMs.coerceAtLeast(1).toInt()
        val progress = (if (spec.running) (spec.plannedMs - (spec.endAtMs - now)) else spec.elapsedMs)
            .coerceIn(0, spec.plannedMs.coerceAtLeast(1)).toInt()
        if (live) {
            builder
                .setStyle(
                    Notification.ProgressStyle()
                        .addProgressSegment(Notification.ProgressStyle.Segment(max))
                        .setProgress(progress),
                )
                .addExtras(Bundle().apply { putBoolean(EXTRA_REQUEST_PROMOTED, true) })
            if (spec.running) {
                val minutes = Math.abs(spec.endAtMs - now) / 60000
                builder.setShortCriticalText("${if (overtime) "+" else ""}$minutes")
            }
        } else {
            builder.setProgress(max, progress, false)
        }
        manager(c).notify(ONGOING_ID, builder.build())
        scheduleAlarms(c, spec)
        return mapOf("mode" to if (live) "live" else "fallback")
    }

    /** Removes the notification and every alarm; forgets the spec. */
    fun clear(c: Context) {
        hide(c)
        TimerSpec.clear(c)
        SurfaceActions.redraw(c)
    }

    private fun hide(c: Context) {
        cancelAlarms(c)
        manager(c).cancel(ONGOING_ID)
        manager(c).cancel(ALERT_ID)
        manager(c).cancel(CHIME_ID)
    }

    /**
     * Shows [spec] before Dart has stored it, or again after a tap was taken
     * back. A timer that has no session yet is left to Dart.
     */
    fun drawEarly(c: Context, spec: TimerSpec?) {
        when {
            spec == null -> hide(c)
            spec.sessionId.isNotEmpty() -> show(c, spec, persist = false)
        }
    }

    private fun alarmIntent(c: Context, kind: String, code: Int): PendingIntent =
        PendingIntent.getBroadcast(
            c,
            code,
            Intent(c, TimerAlarmReceiver::class.java)
                .setAction("com.furkan.task_flow.TIMER_ALARM_$code")
                .putExtra("kind", kind),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    private fun cancelAlarms(c: Context) {
        val am = c.getSystemService(AlarmManager::class.java)
        am.cancel(alarmIntent(c, "end", CODE_END))
        for (i in 0 until MAX_CHIMES) am.cancel(alarmIntent(c, "chime", CODE_CHIME + i))
    }

    private fun scheduleAlarms(c: Context, spec: TimerSpec) {
        cancelAlarms(c)
        if (!spec.running) return
        val am = c.getSystemService(AlarmManager::class.java)
        val now = System.currentTimeMillis()
        fun set(at: Long, kind: String, code: Int) {
            try {
                am.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarmIntent(c, kind, code))
            } catch (e: SecurityException) {
                am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, alarmIntent(c, kind, code))
            }
        }
        if (spec.endAtMs > now) set(spec.endAtMs, "end", CODE_END)
        spec.chimes.filter { it > now }.take(MAX_CHIMES).forEachIndexed { i, at ->
            set(at, "chime", CODE_CHIME + i)
        }
    }

    /** An alarm fired: the plan ran out (alert + overtime) or a chime is due. */
    fun onAlarm(c: Context, kind: String) {
        val spec = TimerSpec.load(c) ?: return
        if (!spec.running) return
        ensureChannels(c)
        when (kind) {
            "end" -> {
                show(c, spec, persist = false)
                // From here on the widgets count up.
                SurfaceActions.redraw(c)
                val alert = Notification.Builder(c, alertChannel(spec.alertSound, spec.alertVibrate))
                    .setSmallIcon(R.drawable.ic_stat_timer)
                    .setContentTitle(spec.timeUpTitle)
                    .setContentText(spec.timeUpText)
                    .setAutoCancel(true)
                    .setCategory(Notification.CATEGORY_REMINDER)
                    .setContentIntent(openIntent(c))
                    .build()
                manager(c).notify(ALERT_ID, alert)
            }
            "chime" -> {
                val chime = Notification.Builder(c, CH_CHIME)
                    .setSmallIcon(R.drawable.ic_stat_timer)
                    .setContentTitle(spec.title)
                    .setContentText(spec.chimeText)
                    .setTimeoutAfter(5000)
                    .setCategory(Notification.CATEGORY_REMINDER)
                    .setContentIntent(openIntent(c))
                    .build()
                manager(c).notify(CHIME_ID, chime)
            }
        }
    }

    /** Removes only the posted notification (the stored spec stays). */
    fun dismissOngoing(c: Context) = manager(c).cancel(ONGOING_ID)

    /** After a reboot the stored notification is posted again. */
    fun restore(c: Context) {
        val spec = TimerSpec.load(c) ?: return
        show(c, spec, persist = false)
    }

    // --- Do Not Disturb (ROADMAP 1.8.11) ---------------------------------

    private const val DND_PREFS = "timer_dnd"
    private const val DND_PREVIOUS = "previous"

    fun dndAccessGranted(c: Context): Boolean = manager(c).isNotificationPolicyAccessGranted

    /** Turns Do Not Disturb on, remembering the filter that was set. */
    fun dndOn(c: Context): Boolean {
        val m = manager(c)
        if (!m.isNotificationPolicyAccessGranted) return false
        val prefs = c.getSharedPreferences(DND_PREFS, Context.MODE_PRIVATE)
        if (!prefs.contains(DND_PREVIOUS)) {
            prefs.edit().putInt(DND_PREVIOUS, m.currentInterruptionFilter).apply()
        }
        m.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY)
        return true
    }

    /** Puts the filter back that was set before [dndOn]. */
    fun dndOff(c: Context) {
        val m = manager(c)
        val prefs = c.getSharedPreferences(DND_PREFS, Context.MODE_PRIVATE)
        if (!prefs.contains(DND_PREVIOUS)) return
        val previous = prefs.getInt(DND_PREVIOUS, NotificationManager.INTERRUPTION_FILTER_ALL)
        prefs.edit().remove(DND_PREVIOUS).apply()
        if (m.isNotificationPolicyAccessGranted) m.setInterruptionFilter(previous)
    }

    /** Test hook: sends the PendingIntent of an action like System UI does. */
    fun fireAction(c: Context, title: String): Boolean {
        val posted = manager(c).activeNotifications.firstOrNull { it.id == ONGOING_ID } ?: return false
        val action = posted.notification.actions?.firstOrNull { it.title.toString() == title } ?: return false
        action.actionIntent.send()
        return true
    }

    fun status(c: Context): Map<String, Any?> {
        val posted = manager(c).activeNotifications.firstOrNull { it.id == ONGOING_ID }
        val flags = posted?.notification?.flags ?: 0
        return mapOf(
            "posted" to (posted != null),
            "promoted" to (flags and 0x00040000 != 0),
            "liveSupported" to liveUpdateSupported(c),
            "enabled" to manager(c).areNotificationsEnabled(),
            "sdkInt" to Build.VERSION.SDK_INT,
            "alertPosted" to (manager(c).activeNotifications.any { it.id == ALERT_ID }),
            "chimePosted" to (manager(c).activeNotifications.any { it.id == CHIME_ID }),
        )
    }
}
