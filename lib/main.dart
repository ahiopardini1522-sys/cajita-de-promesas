import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'pantallas/pantalla_cajita.dart';
import 'utilidades/tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await T.cargar();
  runApp(const CajitaDePromesasApp());
}

class CajitaDePromesasApp extends StatelessWidget {
  const CajitaDePromesasApp({super.key});

  static ThemeData _tema(Brightness brillo) => ThemeData(
        useMaterial3: true,
        brightness: brillo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB83242),
          brightness: brillo,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: T.modo,
      builder: (context, modo, _) => MaterialApp(
        title: 'Cajita de Promesas',
        debugShowCheckedModeBanner: false,
        theme: _tema(Brightness.light),
        darkTheme: _tema(Brightness.dark),
        themeMode: modo,
        builder: (context, hijo) {
          // Se actualiza antes de dibujar las pantallas.
          T.oscuro = Theme.of(context).brightness == Brightness.dark;
          return hijo!;
        },
        home: const PantallaCajita(),
      ),
    );
  }
}
