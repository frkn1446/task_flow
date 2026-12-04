package com.furkan.task_flow

import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

/** Opens the app on a `taskflow://` link from a tile, over the shade. */
private fun TileService.openLink(link: String) {
    val intent = Intent(Intent.ACTION_VIEW, Uri.parse(link))
        .setClass(this, MainActivity::class.java)
        .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK)
    if (Build.VERSION.SDK_INT >= 34) {
        startActivityAndCollapse(
            PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT),
        )
    } else {
        @Suppress("DEPRECATION")
        startActivityAndCollapse(intent)
    }
}

/** "Şimdi ne yapsam?" (ROADMAP 3.6.1): opens the suggestion screen. */
class SuggestTileService : TileService() {
    override fun onStartListening() {
        qsTile?.apply {
            state = Tile.STATE_INACTIVE
            updateTile()
        }
    }

    override fun onClick() = openLink("taskflow://suggest")
}

/**
 * The timer tile (ROADMAP 3.6.2): active while a timer runs, the label is
 * what it runs on. A tap pauses or resumes it (through the same receiver as
 * the notification action, so it works with the app closed); with no timer
 * it opens the suggestion screen.
 */
class TimerTileService : TileService() {
    override fun onStartListening() = refresh()

    private fun refresh() {
        val tile = qsTile ?: return
        val spec = TimerSpec.load(this)
        if (spec == null) {
            tile.state = Tile.STATE_INACTIVE
            tile.label = getString(R.string.tile_timer_label)
        } else {
            tile.state = if (spec.running) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
            tile.label = spec.title
        }
        tile.updateTile()
    }

    override fun onClick() {
        val spec = TimerSpec.load(this)
        if (spec == null) {
            openLink("taskflow://suggest")
            return
        }
        sendBroadcast(
            Intent(this, TimerActionReceiver::class.java)
                .setAction("com.furkan.task_flow.TILE_TOGGLE")
                .putExtra("action", if (spec.running) "pause" else "resume")
                .putExtra("sessionId", spec.sessionId),
        )
    }

    companion object {
        /** Asks the system to redraw the tile (timer started, paused, ended). */
        fun refresh(c: Context) {
            try {
                requestListeningState(c, ComponentName(c, TimerTileService::class.java))
            } catch (e: Exception) {
                // A tile that is not added to the shade needs no refresh.
            }
        }
    }
}
