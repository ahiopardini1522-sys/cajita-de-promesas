import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'promesas.dart';

/// La promesa que salió hoy (posición en la lista y color del papelito).
class PromesaDelDia {
  const PromesaDelDia({required this.indice, required this.indiceColor});

  final int indice;
  final int indiceColor;

  Promesa get promesa => todasLasPromesas[indice];
  Color get color => coloresPapelitos[indiceColor];
}

/// Guarda en el celular qué promesa salió hoy y cuáles ya salieron,
/// para que haya una sola por día y no se repitan hasta salir todas.
class AlmacenPromesas {
  static const _kFecha = 'hoy_fecha';
  static const _kIndice = 'hoy_indice';
  static const _kColor = 'hoy_color';
  static const _kUsadas = 'promesas_usadas';
  static const _kHistorial = 'historial';
  static const _kFavoritas = 'favoritas';
  static const _maxHistorial = 400;

  static String _claveDeHoy() {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  /// Devuelve la promesa de hoy si ya se sacó; si no, null.
  Future<PromesaDelDia?> promesaDeHoy() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_kFecha) != _claveDeHoy()) return null;
    final indice = prefs.getInt(_kIndice);
    final color = prefs.getInt(_kColor);
    if (indice == null ||
        color == null ||
        indice >= todasLasPromesas.length ||
        color >= coloresPapelitos.length) {
      return null;
    }
    return PromesaDelDia(indice: indice, indiceColor: color);
  }

  /// Saca una promesa nueva al azar entre las que todavía no salieron.
  Future<PromesaDelDia> sacarPromesaNueva() async {
    final prefs = await SharedPreferences.getInstance();
    final azar = math.Random();

    final usadas = (prefs.getStringList(_kUsadas) ?? const <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .toSet();

    var disponibles = [
      for (var i = 0; i < todasLasPromesas.length; i++)
        if (!usadas.contains(i)) i,
    ];
    if (disponibles.isEmpty) {
      // Ya salieron todas: se vuelve a llenar la cajita.
      usadas.clear();
      disponibles = List<int>.generate(todasLasPromesas.length, (i) => i);
    }

    final indice = disponibles[azar.nextInt(disponibles.length)];
    final color = azar.nextInt(coloresPapelitos.length);
    usadas.add(indice);

    await prefs.setStringList(
      _kUsadas,
      usadas.map((e) => e.toString()).toList(),
    );
    await prefs.setString(_kFecha, _claveDeHoy());
    await prefs.setInt(_kIndice, indice);
    await prefs.setInt(_kColor, color);
    await _anotarEnHistorial(prefs, DateTime.now(), indice, color);

    return PromesaDelDia(indice: indice, indiceColor: color);
  }

  // ---------- Historial ----------

  static String _fechaCorta(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Future<void> _anotarEnHistorial(
    SharedPreferences prefs,
    DateTime fecha,
    int indice,
    int color,
  ) async {
    final lista = prefs.getStringList(_kHistorial) ?? <String>[];
    final dia = _fechaCorta(fecha);
    lista.removeWhere((e) => e.startsWith('$dia|'));
    lista.insert(0, '$dia|$indice|$color');
    if (lista.length > _maxHistorial) {
      lista.removeRange(_maxHistorial, lista.length);
    }
    await prefs.setStringList(_kHistorial, lista);
  }

  /// Las promesas que fueron saliendo, de la más nueva a la más vieja.
  Future<List<EntradaHistorial>> historial() async {
    final prefs = await SharedPreferences.getInstance();
    // Si hoy salió una antes de que existiera el historial, se anota.
    final hoy = await promesaDeHoy();
    final lista = prefs.getStringList(_kHistorial) ?? <String>[];
    if (hoy != null && !lista.any((e) => e.startsWith('${_fechaCorta(DateTime.now())}|'))) {
      await _anotarEnHistorial(prefs, DateTime.now(), hoy.indice, hoy.indiceColor);
    }
    final resultado = <EntradaHistorial>[];
    for (final e in prefs.getStringList(_kHistorial) ?? <String>[]) {
      final partes = e.split('|');
      if (partes.length != 3) continue;
      final fecha = DateTime.tryParse(partes[0]);
      final indice = int.tryParse(partes[1]);
      final color = int.tryParse(partes[2]);
      if (fecha == null ||
          indice == null ||
          color == null ||
          indice >= todasLasPromesas.length ||
          color >= coloresPapelitos.length) {
        continue;
      }
      resultado.add(EntradaHistorial(
        fecha: fecha,
        promesa: PromesaDelDia(indice: indice, indiceColor: color),
      ));
    }
    return resultado;
  }

  // ---------- Favoritas ----------

  /// Posiciones de las promesas favoritas, de la última marcada a la primera.
  Future<List<int>> favoritas() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_kFavoritas) ?? const <String>[])
        .map(int.tryParse)
        .whereType<int>()
        .where((i) => i < todasLasPromesas.length)
        .toList();
  }

  Future<bool> esFavorita(int indice) async =>
      (await favoritas()).contains(indice);

  /// Marca o desmarca una favorita. Devuelve si quedó marcada.
  Future<bool> alternarFavorita(int indice) async {
    final prefs = await SharedPreferences.getInstance();
    final lista = await favoritas();
    final quedaMarcada = !lista.contains(indice);
    if (quedaMarcada) {
      lista.insert(0, indice);
    } else {
      lista.remove(indice);
    }
    await prefs.setStringList(
      _kFavoritas,
      lista.map((e) => e.toString()).toList(),
    );
    return quedaMarcada;
  }
}

/// Una promesa del historial con el día en que salió.
class EntradaHistorial {
  const EntradaHistorial({required this.fecha, required this.promesa});

  final DateTime fecha;
  final PromesaDelDia promesa;
}
