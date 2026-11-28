package com.example.flutter_application_rest_for_more

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import com.gdelataillade.alarm.api.AlarmApiImpl

/**
 * Emergency unlock on the block screen ended the focus session, maybe while
 * Rest For More is closed: removes the countdown and stops the end alarms,
 * so nothing rings for a session that's already over.
 */
class EmergencyUnlockReceiver : BroadcastReceiver() {
    companion object {
        // Same ids as TimerNotificationService: session end, break end.
        private val FOCUS_ALARM_IDS = listOf(1L, 2L)
    }

    override fun onReceive(context: Context, intent: Intent) {
        context.getSystemService(NotificationManager::class.java)
            ?.cancel(MainActivity.NOTIFICATION_ID)

        val alarms = AlarmApiImpl(context.applicationContext)
        for (id in FOCUS_ALARM_IDS) {
            runCatching { alarms.stopAlarm(id) { } }
                .onFailure { Log.w("EmergencyUnlock", "Stopping alarm $id failed", it) }
        }
    }
}