package com.kaal.drishti

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject

/**
 * "Timings" home-screen widget: the current choghadiya, a countdown to the
 * next one, and a countdown to the start or end of Rahu Kaal.
 *
 * The Flutter side pushes the timing lists for several days as JSON (key
 * "timings"; the native side cannot run the astronomy engine). Countdowns are
 * Chronometers, which the launcher ticks by itself, so the app is never woken
 * every second. An inexact alarm (setWindow, no exact-alarm permission)
 * redraws the widget at the next boundary; it is re-armed after a reboot, an
 * app update or a clock change.
 */
class TimingsWidgetProvider : HomeWidgetProvider() {
    private class Slot(val start: Long, val end: Long, val json: JSONObject)

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val data = try {
            JSONObject(widgetData.getString(KEY, null) ?: "{}")
        } catch (e: Exception) {
            JSONObject()
        }
        val now = System.currentTimeMillis()
        val slots = parse(data.optJSONArray("slots"))
        val rahu = parse(data.optJSONArray("rahu"))
        val current = slots.indexOfFirst { now >= it.start && now < it.end }
        val nextRahu = rahu.firstOrNull { it.end > now }

        for (id in appWidgetIds) {
            val views = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                // The launcher picks the layout that fits the widget's size.
                RemoteViews(
                    mapOf(
                        SizeF(110f, 40f) to build(context, data, slots, current, nextRahu, now, compact = true),
                        SizeF(200f, 100f) to build(context, data, slots, current, nextRahu, now, compact = false),
                    ),
                )
            } else {
                val minHeight = appWidgetManager.getAppWidgetOptions(id)
                    .getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110)
                build(context, data, slots, current, nextRahu, now, compact = minHeight < 100)
            }
            appWidgetManager.updateAppWidget(id, views)
        }

        // Redraw at the next boundary: the end of this choghadiya or a Rahu
        // Kaal start/end, whichever comes first.
        val boundaries = listOfNotNull(
            if (current >= 0) slots[current].end else slots.firstOrNull { it.start > now }?.start,
            nextRahu?.let { if (it.start > now) it.start else it.end },
        )
        schedule(context, boundaries.minOrNull())
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        onUpdate(context, appWidgetManager, intArrayOf(appWidgetId), HomeWidgetPlugin.getData(context))
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        schedule(context, null)
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_TICK,
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_LOCALE_CHANGED,
            -> updateAll(context)
            else -> super.onReceive(context, intent)
        }
    }

    private fun updateAll(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(ComponentName(context, TimingsWidgetProvider::class.java))
        if (ids.isEmpty()) {
            schedule(context, null)
            return
        }
        onUpdate(context, manager, ids, HomeWidgetPlugin.getData(context))
    }

    private fun build(
        context: Context,
        data: JSONObject,
        slots: List<Slot>,
        current: Int,
        nextRahu: Slot?,
        now: Long,
        compact: Boolean,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.timings_widget)
        val colors = data.optJSONObject("colors") ?: JSONObject()
        fun color(name: String, fallback: Int) = if (colors.has(name)) colors.optLong(name).toInt() else fallback
        val bg = color("bg", Color.rgb(0x0B, 0x10, 0x26))
        val fg = color("fg", Color.rgb(0xED, 0xEA, 0xF6))
        val muted = color("muted", Color.rgb(0xB9, 0xB6, 0xC9))
        val accent = color("accent", Color.rgb(0xE8, 0xC2, 0x6E))
        val good = color("good", Color.rgb(0x9D, 0xB0, 0xFF))
        val bad = color("bad", Color.rgb(0xFF, 0xB4, 0xAB))

        // Rounded background: a white shape tinted with the theme's surface.
        views.setInt(R.id.timings_bg, "setColorFilter", bg or (0xFF shl 24))
        views.setInt(R.id.timings_bg, "setImageAlpha", Color.alpha(bg))
        views.setInt(R.id.timings_outline, "setColorFilter", color("outline", Color.rgb(0x3A, 0x44, 0x75)))
        views.setTextColor(R.id.timings_title, accent)
        views.setTextColor(R.id.timings_now_name, fg)
        views.setTextColor(R.id.timings_now_until, muted)
        views.setTextColor(R.id.timings_next_label, muted)
        views.setTextColor(R.id.timings_next_timer, fg)
        views.setTextColor(R.id.timings_rahu_label, muted)
        views.setTextColor(R.id.timings_rahu_timer, fg)

        views.setTextViewText(R.id.timings_title, data.optString("title", "Drishti"))
        views.setViewVisibility(R.id.timings_title, if (compact) View.GONE else View.VISIBLE)

        val slot = slots.getOrNull(current)
        if (slot == null) {
            // No data for now yet: ask the user to open the app once.
            views.setTextViewText(
                R.id.timings_now_name,
                HomeWidgetPlugin.getData(context).getString("fallback", "Open Drishti to refresh"),
            )
            views.setViewVisibility(R.id.timings_now_badge, View.GONE)
            views.setViewVisibility(R.id.timings_now_until, View.GONE)
            views.setViewVisibility(R.id.timings_next_row, View.GONE)
            views.setViewVisibility(R.id.timings_rahu_row, View.GONE)
            views.setOnClickPendingIntent(R.id.timings_root, launch(context, panchang = false))
            return views
        }

        val isGood = slot.json.optBoolean("g")
        views.setTextViewText(R.id.timings_now_name, slot.json.optString("n"))
        views.setTextViewText(R.id.timings_now_badge, data.optString(if (isGood) "good" else "avoid"))
        views.setTextColor(R.id.timings_now_badge, if (isGood) good else bad)
        views.setViewVisibility(R.id.timings_now_badge, View.VISIBLE)
        views.setTextViewText(R.id.timings_now_until, slot.json.optString("u"))
        views.setViewVisibility(R.id.timings_now_until, if (compact) View.GONE else View.VISIBLE)

        val nextLabel = slot.json.optString("x")
        if (nextLabel.isEmpty()) {
            views.setViewVisibility(R.id.timings_next_row, View.GONE)
        } else {
            views.setViewVisibility(R.id.timings_next_row, View.VISIBLE)
            views.setTextViewText(R.id.timings_next_label, nextLabel)
            countdown(views, R.id.timings_next_timer, slot.end, now)
        }

        if (compact || nextRahu == null) {
            views.setViewVisibility(R.id.timings_rahu_row, View.GONE)
        } else {
            val inside = now >= nextRahu.start
            views.setViewVisibility(R.id.timings_rahu_row, View.VISIBLE)
            views.setTextViewText(R.id.timings_rahu_label, data.optString(if (inside) "rahuEnds" else "rahuStarts"))
            views.setTextColor(R.id.timings_rahu_label, if (inside) bad else muted)
            countdown(views, R.id.timings_rahu_timer, if (inside) nextRahu.end else nextRahu.start, now)
        }

        views.setOnClickPendingIntent(R.id.timings_root, launch(context, panchang = true))
        return views
    }

    /** A Chronometer counting down to [target] (epoch ms), ticked by the launcher. */
    private fun countdown(views: RemoteViews, id: Int, target: Long, now: Long) {
        views.setChronometer(id, SystemClock.elapsedRealtime() + (target - now), null, true)
        views.setChronometerCountDown(id, true)
    }

    /** Opens the app; on the Panchang tab when [panchang] (a Flutter deep link). */
    private fun launch(context: Context, panchang: Boolean): PendingIntent {
        val intent = if (panchang) {
            Intent(context, MainActivity::class.java)
                .setAction(Intent.ACTION_VIEW)
                .setData(Uri.parse(PANCHANG_LINK))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        } else {
            context.packageManager.getLaunchIntentForPackage(context.packageName)
                ?: Intent(context, MainActivity::class.java)
        }
        return PendingIntent.getActivity(
            context, if (panchang) 11 else 10, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun parse(array: JSONArray?): List<Slot> {
        if (array == null) return emptyList()
        return (0 until array.length()).mapNotNull { i ->
            val o = array.optJSONObject(i) ?: return@mapNotNull null
            Slot(o.optLong("s"), o.optLong("e"), o)
        }.sortedBy { it.start }
    }

    companion object {
        private const val KEY = "timings"
        private const val ACTION_TICK = "com.kaal.drishti.action.TIMINGS_TICK"
        private const val PANCHANG_LINK = "drishti://widget/panchang"

        /**
         * Arms (or with null cancels) the redraw alarm. Inexact by design: no
         * exact-alarm permission is needed. Android 12+ may stretch the window
         * to about ten minutes; until then the countdown shows a small negative
         * time. RTC (not wakeup): a sleeping phone is not woken, and the update
         * runs as soon as it wakes.
         */
        fun schedule(context: Context, at: Long?) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val intent = Intent(context, TimingsWidgetProvider::class.java).setAction(ACTION_TICK)
            val pending = PendingIntent.getBroadcast(
                context, 0, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            alarms.cancel(pending)
            if (at == null) return
            // A second past the boundary, so the redraw sees the new period.
            val trigger = maxOf(at + 1_000, System.currentTimeMillis() + 1_000)
            alarms.setWindow(AlarmManager.RTC, trigger, 60_000, pending)
        }
    }
}
