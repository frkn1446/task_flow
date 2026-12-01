package com.furkan.timer_spike

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Live Update bridge spike (ROADMAP 0.2.4).
 *
 * Android 16 promotes an ongoing notification to a Live Update (status bar
 * chip, top of the lock screen) when it asks for promotion, has promotable
 * characteristics (ongoing, title, standard/ProgressStyle, not colorized)
 * and the user allows POST_PROMOTED_NOTIFICATIONS. The builder setter
 * setRequestPromotedOngoing() only exists from API 36.1, so the request is
 * written as the extra it sets; compileSdk stays 36.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(status())
                    "show" -> show(
                        title = call.argument<String>("title")!!,
                        progress = call.argument<Int>("progress")!!,
                        max = call.argument<Int>("max")!!,
                        endAt = (call.argument<Number>("endAt")!!).toLong(),
                        forceFallback = call.argument<Boolean>("forceFallback") ?: false,
                        result = result,
                    )
                    "fireAction" -> result.success(
                        fireAction(
                            id = call.argument<Int>("id")!!,
                            title = call.argument<String>("title")!!,
                        ),
                    )
                    else -> result.notImplemented()
                }
            }
    }

    private val manager: NotificationManager
        get() = getSystemService(NotificationManager::class.java)

    private fun liveUpdateSupported(): Boolean =
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA &&
            manager.canPostPromotedNotifications()

    private fun status(): Map<String, Any?> = mapOf(
        "sdkInt" to Build.VERSION.SDK_INT,
        "sdkIntFull" to sdkIntFull(),
        "canPostPromoted" to liveUpdateSupported(),
        "autostart" to intent.getBooleanExtra("autostart", false),
        "alarmIn" to intent.getIntExtra("alarmIn", 0),
    )

    /**
     * Test hook: sends the PendingIntent of a notification action exactly as
     * System UI does on a tap. UiAutomator cannot query the shade while a
     * chronometer redraws it every second (never idle), so Patrol cannot tap.
     */
    private fun fireAction(id: Int, title: String): Boolean {
        val posted = manager.activeNotifications.firstOrNull { it.id == id } ?: return false
        val action = posted.notification.actions?.firstOrNull { it.title.toString() == title }
            ?: return false
        action.actionIntent.send()
        return true
    }

    private fun sdkIntFull(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
            // SDK_INT_FULL = major * 100000 + minor (36.1 -> 3600001).
            val full = Build.VERSION.SDK_INT_FULL
            "${full / 100000}.${full % 100000}"
        } else {
            Build.VERSION.SDK_INT.toString()
        }

    private fun show(
        title: String,
        progress: Int,
        max: Int,
        endAt: Long,
        forceFallback: Boolean,
        result: MethodChannel.Result,
    ) {
        manager.createNotificationChannel(
            NotificationChannel(LIVE_CHANNEL, "Live timer", NotificationManager.IMPORTANCE_DEFAULT),
        )
        val live = !forceFallback && liveUpdateSupported()
        val builder = Notification.Builder(this, LIVE_CHANNEL)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText("Project spike")
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(true)
            .setWhen(endAt)
            .setUsesChronometer(true)
            .setChronometerCountDown(true)
        if (live) {
            builder
                .setStyle(
                    Notification.ProgressStyle()
                        .addProgressSegment(Notification.ProgressStyle.Segment(max))
                        .setProgress(progress),
                )
                .setShortCriticalText("${(endAt - System.currentTimeMillis()) / 60000} min")
                .addExtras(Bundle().apply { putBoolean(EXTRA_REQUEST_PROMOTED_ONGOING, true) })
        } else {
            // Android < 16 or promotion not allowed: plain ongoing progress.
            builder.setProgress(max, progress, false)
        }
        val notification = builder.build()
        manager.notify(LIVE_ID, notification)
        // The system sets FLAG_PROMOTED_ONGOING asynchronously while enqueuing.
        Handler(Looper.getMainLooper()).postDelayed({
            val posted = manager.activeNotifications.firstOrNull { it.id == LIVE_ID }
            val flags = posted?.notification?.flags ?: 0
            val promotable = Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA &&
                notification.hasPromotableCharacteristics()
            result.success(
                mapOf(
                    "mode" to if (live) "live" else "fallback",
                    "posted" to (posted != null),
                    "promotable" to promotable,
                    "promoted" to (flags and FLAG_PROMOTED_ONGOING != 0),
                ),
            )
        }, 800)
    }

    companion object {
        private const val CHANNEL = "spike/live_update"
        private const val LIVE_CHANNEL = "live_timer"
        private const val LIVE_ID = 2
        private const val EXTRA_REQUEST_PROMOTED_ONGOING = "android.requestPromotedOngoing"
        private const val FLAG_PROMOTED_ONGOING = 0x00040000
    }
}
