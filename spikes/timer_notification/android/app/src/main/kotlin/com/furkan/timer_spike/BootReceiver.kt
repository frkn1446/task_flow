package com.furkan.timer_spike

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * ROADMAP 0.2.5: after BOOT_COMPLETED, run the Dart entrypoint `bootMain` in
 * a headless engine so the ongoing timer notification is rebuilt from the
 * database. Scheduled (zoned) notifications are re-registered separately by
 * flutter_local_notifications' own ScheduledNotificationBootReceiver.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return
        val app = context.applicationContext
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)
        engine = FlutterEngine(app).also {
            it.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "bootMain"),
            )
        }
    }

    companion object {
        // Kept alive for the process lifetime; the spike does not tear it down.
        private var engine: FlutterEngine? = null
    }
}
