package app.daycounter

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import java.time.LocalDate
import java.time.ZoneId
import java.time.temporal.ChronoUnit
import kotlin.math.abs
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

/**
 * Draws the items saved by the app. The app hands over one number per day, so
 * the widget changes at midnight without the app running.
 */
class DayCountWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { render(context, manager, it) }
        scheduleMidnight(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        manager: AppWidgetManager,
        id: Int,
        options: Bundle,
    ) = render(context, manager, id)

    override fun onDisabled(context: Context) {
        alarms(context)?.cancel(refreshIntent(context))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        when (intent.action) {
            ACTION_REFRESH, Intent.ACTION_TIMEZONE_CHANGED, Intent.ACTION_TIME_CHANGED -> {
                val manager = AppWidgetManager.getInstance(context)
                val ids = manager.getAppWidgetIds(
                    ComponentName(context, DayCountWidgetProvider::class.java),
                )
                if (ids.isNotEmpty()) onUpdate(context, manager, ids)
            }
        }
    }

    private fun render(context: Context, manager: AppWidgetManager, id: Int) {
        val views = RemoteViews(context.packageName, R.layout.day_count_widget)
        views.removeAllViews(R.id.day_count_rows)

        val items = items(context)
        val height = manager.getAppWidgetOptions(id)
            .getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
        val rows = ((height - PADDING_DP) / ROW_DP).coerceIn(1, MAX_ROWS)

        if (items.length() == 0) {
            views.addView(R.id.day_count_rows, message(context, R.string.day_count_empty))
        } else if (rows == 1 || items.length() == 1) {
            views.addView(R.id.day_count_rows, item(context, items.getJSONObject(0), true))
        } else {
            for (i in 0 until minOf(rows, items.length())) {
                views.addView(R.id.day_count_rows, item(context, items.getJSONObject(i), false))
            }
        }

        views.setOnClickPendingIntent(
            R.id.day_count_root,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )
        manager.updateAppWidget(id, views)
    }

    private fun items(context: Context): JSONArray {
        val payload = HomeWidgetPlugin.getData(context).getString(DATA_KEY, null)
            ?: return JSONArray()
        return try {
            JSONObject(payload).getJSONArray("items")
        } catch (_: JSONException) {
            JSONArray()
        }
    }

    private fun message(context: Context, text: Int): RemoteViews =
        RemoteViews(context.packageName, R.layout.day_count_message).apply {
            setTextViewText(R.id.day_count_message, context.getString(text))
        }

    private fun item(context: Context, item: JSONObject, large: Boolean): RemoteViews {
        val numbers = item.getJSONArray("numbers")
        val index = ChronoUnit.DAYS.between(
            LocalDate.parse(item.getString("start")),
            LocalDate.now(),
        ).toInt()
        // Older than the handed-over days, or the clock was set back.
        if (index < 0 || index >= numbers.length()) {
            return message(context, R.string.day_count_open)
        }
        val number = numbers.getInt(index)
        val layout = if (large) R.layout.day_count_large else R.layout.day_count_row
        return RemoteViews(context.packageName, layout).apply {
            setTextViewText(R.id.day_count_title, item.getString("title"))
            setTextViewText(R.id.day_count_number, abs(number).toString())
            setTextColor(R.id.day_count_number, item.getLong("color").toInt())
            setTextViewText(
                R.id.day_count_caption,
                caption(context, item.getString("kind"), number),
            )
        }
    }

    /** The same words as under the number in the app. */
    private fun caption(context: Context, kind: String, number: Int): String {
        val count = abs(number)
        val plural = when {
            kind == "since" && number < 0 -> R.plurals.day_count_to_start
            kind == "since" -> R.plurals.day_count_days
            number == 0 -> return context.getString(R.string.day_count_today)
            number > 0 -> R.plurals.day_count_left
            else -> R.plurals.day_count_ago
        }
        return context.resources.getQuantityString(plural, count)
    }

    private fun scheduleMidnight(context: Context) {
        val midnight = LocalDate.now().plusDays(1)
            .atStartOfDay(ZoneId.systemDefault())
            .toInstant()
            .toEpochMilli()
        // Inexact and without waking the device; no permission needed.
        alarms(context)?.set(AlarmManager.RTC, midnight + 1000, refreshIntent(context))
    }

    private fun alarms(context: Context) =
        context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager

    private fun refreshIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, DayCountWidgetProvider::class.java).setAction(ACTION_REFRESH),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private companion object {
        const val ACTION_REFRESH = "app.daycounter.widget.REFRESH"

        /** Same key as `SystemHomeScreenWidget.dataKey` in the app. */
        const val DATA_KEY = "payload"
        const val PADDING_DP = 24
        const val ROW_DP = 44
        const val MAX_ROWS = 6
    }
}
