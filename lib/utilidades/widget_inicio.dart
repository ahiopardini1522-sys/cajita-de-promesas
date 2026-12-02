import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

import '../datos/almacen_promesas.dart';

/// Pasa la promesa de hoy al widget de la pantalla de inicio.
Future<void> actualizarWidget(PromesaDelDia hoy) async {
  try {
    final d = DateTime.now();
    final fecha = '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    final claro = Color.lerp(hoy.color, Colors.white, 0.55)!;
    final hex =
        (claro.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    await HomeWidget.saveWidgetData<String>('fecha', fecha);
    await HomeWidget.saveWidgetData<String>('texto', hoy.promesa.texto);
    await HomeWidget.saveWidgetData<String>('cita', hoy.promesa.cita);
    await HomeWidget.saveWidgetData<String>('color', hex);
    await HomeWidget.updateWidget(androidName: 'PromesaWidget');
  } catch (_) {
    // Si el widget no está puesto o falla, la app sigue igual.
  }
}

/// Le avisa al widget que revise el día (por si cambió).
Future<void> refrescarWidget() async {
  try {
    await HomeWidget.updateWidget(androidName: 'PromesaWidget');
  } catch (_) {}
}
