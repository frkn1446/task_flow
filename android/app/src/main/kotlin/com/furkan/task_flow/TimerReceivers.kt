package com.furkan.task_flow

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** An exact alarm of the timer: the plan ran out, or a reminder chime. */
class TimerAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        TimerNotifications.onAlarm(context.applicationContext, intent.getStringExtra("kind") ?: return)
    }
}

/** After a reboot the ongoing notification and its alarms come back. */
class TimerBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED &&
            intent.action != Intent.ACTION_MY_PACKAGE_REPLACED
        ) return
        val app = context.applicationContext
        TimerNotifications.restore(app)
        PlanNotifications.restore(app)
        // Clocks of the widgets count from the last start of the device.
        SurfaceActions.redraw(app)
        WidgetClock.catchUp(app, goAsync())
    }
}

/** The clock or the time zone was changed: everything that shows an hour moves. */
class ClockChangeReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_TIME_CHANGED &&
            intent.action != Intent.ACTION_TIMEZONE_CHANGED
        ) return
        val app = context.applicationContext
        TimerNotifications.restore(app)
        SurfaceActions.redraw(app)
        WidgetClock.catchUp(app, goAsync())
    }
}
