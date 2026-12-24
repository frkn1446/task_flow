package com.furkan.task_flow

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.util.Log
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/**
 * The one way from a tap outside the app (notification, widget, tile) into
 * the database (DNT-34 F7, F8).
 *
 * A tap is drawn on every surface at once: what they show is the stored
 * truth with the taps still under way applied to it ([view]). A headless
 * Dart engine then does the taps one after the other through the same
 * service as the app and stores the new truth. If one fails or takes too
 * long it is dropped, and the surfaces are back at what is stored.
 *
 * Everything here runs on the main thread.
 */
object SurfaceActions {
    private const val TAG = "task_flow"

    /** The system allows a receiver 10 s. */
    private const val LIMIT_MS = 9_000L

    /** How long the engine waits for one more tap before it ends. */
    private const val LINGER_MS = 1_500L

    /** Two taps closer than this are one: the row may have moved between. */
    private const val DOUBLE_TAP_MS = 500L

    /** An engine that has not answered for this long is given up. */
    private const val STUCK_MS = 30_000L

    private class Entry(val job: SurfaceJob, val pending: BroadcastReceiver.PendingResult?)

    private val main = Handler(Looper.getMainLooper())
    private val queue = ArrayDeque<Entry>()
    private var current: Entry? = null
    private var engine: FlutterEngine? = null
    private var waiting: MethodChannel.Result? = null
    private var lastTap = 0L

    /** What every surface shows now. */
    fun view(c: Context): SurfaceView {
        val stored = SurfaceView(TimerSpec.load(c), WidgetSnapshot.load(c))
        return (listOfNotNull(current) + queue).fold(stored) { v, e -> e.job.applyTo(v) ?: v }
    }

    /**
     * Takes one tap; `false` when it was ignored: a second tap, or one on
     * something that is no longer so. [pending] is always finished.
     */
    fun submit(
        context: Context,
        surface: String,
        action: String,
        args: List<String> = emptyList(),
        pending: BroadcastReceiver.PendingResult? = null,
    ): Boolean {
        val app = context.applicationContext
        val before = view(app)
        val tick = SystemClock.elapsedRealtime()
        val job = SurfaceJob(surface, action, args, now(), before.timer?.plannedMs ?: 0)
        if (action == "refresh") {
            if (queue.any { it.job.action == "refresh" }) {
                pending?.finish()
                return false
            }
        } else {
            val double = action != "plus5" && tick - lastTap < DOUBLE_TAP_MS
            if (double || job.applyTo(before) == null) {
                Log.i(TAG, "Ignored $surface/$action")
                redraw(app)
                pending?.finish()
                return false
            }
            lastTap = tick
        }
        val entry = Entry(job, pending)
        queue.addLast(entry)
        if (action != "refresh") {
            redraw(app)
            TimerNotifications.drawEarly(app, view(app).timer)
        }
        main.postDelayed({
            if (drop(entry)) {
                takeBack(app, entry, "took too long")
                // An engine that never came up, or never came back, is no use.
                if (waiting == null && working == null) end(app)
            }
        }, LIMIT_MS)
        pump(app)
        return true
    }

    private fun now() = System.currentTimeMillis()

    /** Draws the widgets and the tile as [view] says. */
    fun redraw(app: Context) {
        AppWidgets.draw(app)
        TimerTileService.refresh(app)
    }

    private fun drop(entry: Entry): Boolean {
        val had = queue.remove(entry) || current === entry
        if (current === entry) current = null
        return had
    }

    /** Back to what is stored. */
    private fun takeBack(app: Context, entry: Entry, why: String) {
        Log.w(TAG, "${entry.job.surface}/${entry.job.action} $why")
        TimerNotifications.drawEarly(app, view(app).timer)
        redraw(app)
        entry.pending?.finish()
    }

    // --- The engine -------------------------------------------------------

    private fun pump(app: Context) {
        if (engine == null) {
            if (queue.isNotEmpty()) startEngine(app)
            return
        }
        if (waiting != null && queue.isNotEmpty()) answer(app)
    }

    /** Hands the waiting engine its next job. */
    private fun answer(app: Context) {
        val result = waiting ?: return
        val entry = queue.removeFirstOrNull() ?: return
        waiting = null
        current = entry
        val e = engine
        main.postDelayed({
            if (engine === e && working === entry) {
                Log.w(TAG, "The headless engine is stuck")
                end(app)
            }
        }, STUCK_MS)
        working = entry
        result.success(
            mapOf(
                "args" to if (entry.job.action == "refresh") {
                    listOf("refresh")
                } else {
                    listOf(entry.job.surface, entry.job.action) + entry.job.args
                },
                "at" to entry.job.at,
                "deviceBit" to deviceBit(app),
            ),
        )
    }

    /** What the engine is busy with, also after it was given up. */
    private var working: Entry? = null

    private fun startEngine(app: Context) {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)
        val e = FlutterEngine(app)
        engine = e
        TimerChannel.register(e, app)
        WidgetChannel.register(e, app)
        MethodChannel(e.dartExecutor.binaryMessenger, "task_flow/headless")
            .setMethodCallHandler { call, result ->
                if (engine !== e) {
                    result.success(null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "next" -> {
                        waiting = result
                        if (queue.isNotEmpty()) {
                            answer(app)
                        } else {
                            main.postDelayed({
                                if (waiting === result) {
                                    waiting = null
                                    result.success(null)
                                }
                            }, LINGER_MS)
                        }
                    }
                    "finished" -> {
                        val entry = working
                        working = null
                        if (entry != null && drop(entry)) {
                            if (call.argument<Boolean>("ok") == true) {
                                redraw(app)
                                entry.pending?.finish()
                            } else {
                                takeBack(app, entry, "failed")
                            }
                        }
                        result.success(null)
                    }
                    "closed" -> {
                        result.success(null)
                        main.post { if (engine === e) end(app) }
                    }
                    else -> result.notImplemented()
                }
            }
        e.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                loader.findAppBundlePath(),
                "package:task_flow/core/notifications/background_entry.dart",
                "surfaceActionMain",
            ),
        )
    }

    private fun end(app: Context) {
        engine?.destroy()
        engine = null
        waiting = null
        working = null
        current?.let {
            current = null
            takeBack(app, it, "lost its engine")
        }
        pump(app)
    }

    /** The bit of this device in `visible_on` (device_class.dart). */
    private fun deviceBit(c: Context) =
        if (c.resources.configuration.smallestScreenWidthDp >= 600) 2 else 1

    // --- Intents ----------------------------------------------------------

    /**
     * A tap as a broadcast. Each one has its own address, so no two of them
     * ever share a PendingIntent, whatever their request codes are.
     */
    fun intent(c: Context, surface: String, action: String, args: List<String>): Intent =
        Intent(c, SurfaceActionReceiver::class.java)
            .setAction(ACTION)
            .setData(
                Uri.Builder().scheme("taskflow-action").authority(surface).appendPath(action)
                    .apply { args.forEach { appendPath(it.ifEmpty { "-" }) } }.build(),
            )
            .addFlags(Intent.FLAG_RECEIVER_FOREGROUND)
            .putExtra(EXTRA_ACTION, action)
            .putExtra(EXTRA_SURFACE, surface)
            .putExtra(EXTRA_ARGS, args.toTypedArray())

    fun pending(c: Context, surface: String, action: String, vararg args: String): PendingIntent =
        PendingIntent.getBroadcast(
            c,
            0,
            intent(c, surface, action, args.toList()),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    const val ACTION = "com.furkan.task_flow.SURFACE_ACTION"
    const val EXTRA_ACTION = "action"
    const val EXTRA_SURFACE = "surface"
    const val EXTRA_ARGS = "args"
}

/** A tap on the notification, a widget or the timer tile. */
class SurfaceActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.getStringExtra(SurfaceActions.EXTRA_ACTION) ?: return
        SurfaceActions.submit(
            context,
            intent.getStringExtra(SurfaceActions.EXTRA_SURFACE) ?: "widget",
            action,
            intent.getStringArrayExtra(SurfaceActions.EXTRA_ARGS)?.toList() ?: emptyList(),
            goAsync(),
        )
    }
}
