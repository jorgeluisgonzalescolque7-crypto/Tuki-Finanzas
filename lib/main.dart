// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/movimiento_cubit.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const TukiApp());
}

class TukiApp extends StatelessWidget {
  const TukiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MovimientoCubit(),
      child: MaterialApp(
        title: 'Tuki',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          // Color de fondo tipo Binance (Gris muy oscuro, casi negro)
          scaffoldBackgroundColor: const Color(0xFF181A20), 
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFFCD535), // Amarillo vibrante (Binance)
            secondary: Color(0xFF0ECB81), // Verde para ingresos
            surface: Color(0xFF2B3139), // Color de las tarjetas
            error: Color(0xFFF6465D), // Rojo para gastos
          ),
          // Hacemos que los inputs y botones tengan bordes suaves
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF2B3139),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFCD535),
              foregroundColor: Colors.black, // Texto negro para contrastar con el amarillo
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}