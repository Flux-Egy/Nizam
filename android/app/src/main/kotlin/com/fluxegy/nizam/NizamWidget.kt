package com.fluxegy.nizam

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

/**
 * The home-screen widget. It only draws what the app last stored with
 * [save]; all the logic (prayer times, the score) stays in Dart.
 */
class NizamWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, views(context))
    }

    companion object {
        private const val PREFS = "nizam_widget"

        /** Stores new text and redraws every placed widget. */
        fun save(context: Context, title: String, subtitle: String, tasks: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit()
                .putString("title", title)
                .putString("subtitle", subtitle)
                .putString("tasks", tasks)
                .apply()
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, NizamWidget::class.java))
            for (id in ids) manager.updateAppWidget(id, views(context))
        }

        private fun views(context: Context): RemoteViews {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.nizam_widget)
            prefs.getString("title", null)?.let { views.setTextViewText(R.id.widget_title, it) }
            prefs.getString("subtitle", null)?.let {
                views.setTextViewText(R.id.widget_subtitle, it)
            }
            prefs.getString("tasks", null)?.let {
                views.setTextViewText(R.id.widget_tasks, it)
            }
            val launch = Intent(context, MainActivity::class.java)
            val pending = PendingIntent.getActivity(
                context,
                0,
                launch,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            return views
        }
    }
}
