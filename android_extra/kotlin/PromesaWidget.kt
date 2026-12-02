package com.ahio.cajita_de_promesas

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/** Widget de la pantalla de inicio con la promesa del día. */
class PromesaWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val hoy = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val fecha = widgetData.getString("fecha", null)
        val texto = widgetData.getString("texto", null)
        val cita = widgetData.getString("cita", null)
        val vigente = fecha == hoy && texto != null

        val color = if (vigente) {
            try {
                Color.parseColor("#" + (widgetData.getString("color", null) ?: "FFE3B3"))
            } catch (e: Exception) {
                Color.parseColor("#FFE3B3")
            }
        } else {
            Color.parseColor("#FFF3E0")
        }

        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.promesa_widget).apply {
                if (vigente) {
                    setTextViewText(R.id.texto, "“$texto”")
                    setTextViewText(R.id.cita, cita ?: "")
                } else {
                    setTextViewText(
                        R.id.texto,
                        "Tu promesa de hoy te espera.\nTocá para abrir la cajita."
                    )
                    setTextViewText(R.id.cita, "")
                }
                setInt(R.id.fondo, "setColorFilter", color)
                setOnClickPendingIntent(
                    R.id.raiz,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
