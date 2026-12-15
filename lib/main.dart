// lib/main.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/movimiento_cubit.dart';
import 'cubits/lote_cubit.dart';
import 'screens/lotes_screen.dart';
import 'screens/home_screen.dart';
import 'screens/active_recall_screen.dart'; // Importamos la nueva pantalla

void main() {
  runApp(const TukiApp());
}

class TukiApp extends StatelessWidget {
  const TukiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => MovimientoCubit()),
        BlocProvider(create: (_) => LoteCubit()),
        BlocProvider(create: (_) => RedCubit()),
      ],
      child: MaterialApp(
        title: 'Tuki',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF181A20), 
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFFCD535), 
            secondary: Color(0xFF0ECB81), 
            surface: Color(0xFF2B3139), 
            error: Color(0xFFF6465D), 
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF2B3139),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: const MainNavigation(), // Llamamos al menú
      ),
    );
  }
}

// ESTE ES EL MENÚ INFERIOR
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // Aquí conectamos tus dos pantallas
  final List<Widget> _screens = [
    const HomeScreen(),
    const ActiveRecallScreen(),
    const LotesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF181A20),
        selectedItemColor: const Color(0xFFFCD535),
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.wallet), label: 'Finanzas'),
          BottomNavigationBarItem(icon: Icon(Icons.psychology), label: 'Aprender'),
          BottomNavigationBarItem(icon: Icon(Icons.layers), label: 'Lotes'),
        ],
      ),
    );
  }
}