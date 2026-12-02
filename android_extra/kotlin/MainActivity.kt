package com.ahio.cajita_de_promesas

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "cajita/recordatorio")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "programar" -> {
                        Recordatorio.programar(
                            this,
                            call.argument<Int>("hora") ?: 8,
                            call.argument<Int>("minuto") ?: 0
                        )
                        result.success(true)
                    }
                    "cancelar" -> {
                        Recordatorio.cancelar(this)
                        result.success(true)
                    }
                    "pedirPermiso" -> {
                        if (Build.VERSION.SDK_INT >= 33 &&
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                            PackageManager.PERMISSION_GRANTED
                        ) {
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 41)
                        }
                        result.success(true)
                    }
                    "probar" -> {
                        Recordatorio.mostrar(this)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
