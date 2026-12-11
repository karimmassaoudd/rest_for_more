package com.khanhtq.app_blocker.persistence

import android.content.Context
import org.json.JSONObject

/**
 * End time of whatever is blocking right now, read from the Flutter app's
 * SharedPreferences ("FlutterSharedPreferences", keys prefixed "flutter.").
 *
 * - A focus session saves "sessionEndTimeMillis".
 * - A morning/evening routine saves "routineBlockedUntilMillis"
 *   (and "routineBlockName", e.g. "Morning routine").
 * They never run at the same time; focus wins if both are set.
 */
object SessionTimes {
    private const val PREFS = "FlutterSharedPreferences"
    private const val FOCUS_END = "flutter.sessionEndTimeMillis"
    private const val ROUTINE_END = "flutter.routineBlockedUntilMillis"
    private const val ROUTINE_NAME = "flutter.routineBlockName"
    private const val ROUTINE_STATE = "flutter.routineSession"
    private const val FOCUS_ATTEMPTS = "flutter.sessionBlockedAttempts"
    private const val ROUTINE_UNLOCK = "flutter.routineEmergencyUnlock"
    
    /** Focus end time, otherwise the routine end time; 0 if neither. */
    fun endMillis(context: Context): Long {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val focus = prefs.getLong(FOCUS_END, 0L)
        return if (focus > 0L) focus else prefs.getLong(ROUTINE_END, 0L)
    }

    /** "Morning routine" while a routine blocks, otherwise null. */
    fun routineName(context: Context): String? =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(ROUTINE_NAME, null)

    /**
     * Emergency unlock: forget the routine, so the app sees it ended, and
     * leave a note ({"period": "morning", "at": millis}) so the app can
     * record it in the history (REST-156). No note after a focus session.
     */
    fun clearRoutine(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val period = runCatching {
            JSONObject(prefs.getString(ROUTINE_STATE, null) ?: "{}").optString("period", "")
        }.getOrDefault("")
        val editor = prefs.edit()
            .remove(ROUTINE_END)
            .remove(ROUTINE_NAME)
            .remove(ROUTINE_STATE)
        if (period.isNotEmpty()) {
            editor.putString(
                ROUTINE_UNLOCK,
                JSONObject().put("period", period)
                    .put("at", System.currentTimeMillis()).toString(),
            )
        }
        editor.apply()
    }

    /**
     * One attempt to open a blocked app during a focus session, counted per
     * app as JSON, e.g. {"com.instagram.android": 4}. Routines aren't counted.
     */
    fun countBlockedAttempt(context: Context, packageName: String) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (prefs.getLong(FOCUS_END, 0L) <= 0L) return
        val counts = runCatching { JSONObject(prefs.getString(FOCUS_ATTEMPTS, null) ?: "{}") }
            .getOrDefault(JSONObject())
        counts.put(packageName, counts.optInt(packageName, 0) + 1)
        prefs.edit().putString(FOCUS_ATTEMPTS, counts.toString()).apply()
    }
}