package com.ahio.cajita_de_promesas

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import java.util.Calendar

/** Recordatorio diario: una alarma por día que muestra una notificación. */
object Recordatorio {
    private const val PREFS = "recordatorio_cajita"
    private const val CANAL = "promesa_diaria"
    const val ACCION = "cajita.RECORDATORIO"

    private fun flags(): Int =
        PendingIntent.FLAG_UPDATE_CURRENT or
            (if (Build.VERSION.SDK_INT >= 23) PendingIntent.FLAG_IMMUTABLE else 0)

    private fun intentAlarma(ctx: Context): PendingIntent = PendingIntent.getBroadcast(
        ctx,
        4100,
        Intent(ctx, RecordatorioReceiver::class.java).setAction(ACCION),
        flags()
    )

    fun programar(ctx: Context, hora: Int, minuto: Int) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean("activo", true)
            .putInt("hora", hora)
            .putInt("minuto", minuto)
            .apply()
        programarSiguiente(ctx)
    }

    fun cancelar(ctx: Context) {
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean("activo", false)
            .apply()
        (ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager).cancel(intentAlarma(ctx))
    }

    fun programarSiguiente(ctx: Context) {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (!p.getBoolean("activo", false)) return
        val c = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, p.getInt("hora", 8))
            set(Calendar.MINUTE, p.getInt("minuto", 0))
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (c.timeInMillis <= System.currentTimeMillis() + 1000) {
            c.add(Calendar.DAY_OF_MONTH, 1)
        }
        val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (Build.VERSION.SDK_INT >= 23) {
            am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, c.timeInMillis, intentAlarma(ctx))
        } else {
            am.set(AlarmManager.RTC_WAKEUP, c.timeInMillis, intentAlarma(ctx))
        }
    }

    /** La app guarda la fecha de la promesa de hoy como "2026-12-1". */
    fun yaSacoLaDeHoy(ctx: Context): Boolean {
        val c = Calendar.getInstance()
        val hoy = "${c.get(Calendar.YEAR)}-${c.get(Calendar.MONTH) + 1}-${c.get(Calendar.DAY_OF_MONTH)}"
        return ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.hoy_fecha", null) == hoy
    }

    fun mostrar(ctx: Context) {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= 26) {
            val canal = NotificationChannel(
                CANAL,
                "Promesa del día",
                NotificationManager.IMPORTANCE_DEFAULT
            )
            canal.description = "Recordatorio diario para abrir la cajita"
            nm.createNotificationChannel(canal)
        }
        val abrir = PendingIntent.getActivity(
            ctx,
            4101,
            Intent(ctx, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            flags()
        )
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(ctx, CANAL)
        } else {
            Notification.Builder(ctx)
        }
        val texto = "Abrí la cajita y descubrí la promesa de Dios para vos hoy."
        val n = builder
            .setSmallIcon(R.drawable.ic_notificacion)
            .setContentTitle("Tu promesa de hoy te espera 🎁")
            .setContentText(texto)
            .setStyle(Notification.BigTextStyle().bigText(texto))
            .setContentIntent(abrir)
            .setAutoCancel(true)
            .setColor(0xFFB83242.toInt())
            .build()
        nm.notify(4102, n)
    }
}

class RecordatorioReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent) {
        if (intent.action == Recordatorio.ACCION && !Recordatorio.yaSacoLaDeHoy(ctx)) {
            try {
                Recordatorio.mostrar(ctx)
            } catch (e: Exception) {
            }
        }
        // Siempre deja programado el del día siguiente (también al prender el celular).
        Recordatorio.programarSiguiente(ctx)
    }
}
