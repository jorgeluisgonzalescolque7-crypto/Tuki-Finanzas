// lib/screens/home_screen.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/movimiento_cubit.dart';
import '../cubits/movimiento_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            // El Tucán Tuki
            const Text('🦜', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'Tuki',
                    style: TextStyle(
                      color: Color(0xFFFCD535),
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                  TextSpan(
                    text: ' Finanzas',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // BOTÓN PARA SIMULAR SINCRONIZACIÓN
          IconButton(
            icon: const Icon(Icons.cloud_sync, color: Color(0xFFFCD535)),
            tooltip: 'Sincronizar con la nube',
            onPressed: () {
              // Disparamos el evento al Cubit (UDF)
              context.read<MovimientoCubit>().sincronizarMovimientos();

              // Mostramos feedback visual
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Conectando con el servidor...'),
                  backgroundColor: Color(0xFF0ECB81),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<MovimientoCubit, MovimientoState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFCD535)),
            );
          }

          if (state.errorMessage != null) {
            return Center(child: TextButton(
              onPressed: context.read<MovimientoCubit>().cargarMovimientos,
              child: const Text('Error local. Reintentar consulta'),
            ));
          }
          if (state.movimientos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🦜', style: TextStyle(fontSize: 80)),
                  const SizedBox(height: 16),
                  Text(
                    '¡Hola! Soy Tuki.\nAún no tienes movimientos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[400], fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.movimientos.length,
              itemBuilder: (context, index) {
                final mov = state.movimientos[index];
                final esGasto = mov.tipo == 'GASTO';
                final colorMonto = esGasto ? const Color(0xFFF6465D) : const Color(0xFF0ECB81);

                // Animación de entrada para cada tarjeta
                return TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: Duration(milliseconds: 300 + (index.clamp(0, 5).toInt() * 100)),
                  builder: (context, double value, child) {
                    return Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: Opacity(opacity: value, child: child),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B3139),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorMonto.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          esGasto ? Icons.arrow_downward : Icons.arrow_upward,
                          color: colorMonto,
                        ),
                      ),
                      title: Text(
                        mov.descripcion,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                // Si está sincronizado es verde, si está pendiente es amarillo
                                color: mov.estadoSync == 'SINCRONIZADO'
                                    ? const Color(0xFF0ECB81).withValues(alpha: 0.2)
                                    : const Color(0xFFFCD535).withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                mov.estadoSync,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: mov.estadoSync == 'SINCRONIZADO'
                                      ? const Color(0xFF0ECB81)
                                      : const Color(0xFFFCD535),
                                  fontWeight: FontWeight.bold
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${esGasto ? '-' : '+'} Bs ${mov.monto.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: colorMonto,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline, color: Colors.grey[500]),
                            onPressed: () {
                              context.read<MovimientoCubit>().eliminarMovimiento(mov.id);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(context),
        backgroundColor: const Color(0xFFFCD535),
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo', style: TextStyle(fontWeight: FontWeight.bold)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  // Formulario actualizado con bordes suaves
  void _mostrarFormulario(BuildContext context) {
    var descripcion = '';
    var importe = '';
    String tipoSeleccionado = 'GASTO';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF181A20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Registrar Movimiento', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (valor) => descripcion = valor,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  labelStyle: TextStyle(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (valor) => importe = valor,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Monto (Bs)',
                  labelStyle: TextStyle(color: Colors.grey),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B3139),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: DropdownButtonHideUnderline(
                  child: StatefulBuilder(
                    builder: (context, actualizarTipo) {
                      return DropdownButton<String>(
                        value: tipoSeleccionado,
                        dropdownColor: const Color(0xFF2B3139),
                        isExpanded: true,
                        icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFFCD535)),
                        items: ['GASTO', 'INGRESO'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value, style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (nuevoValor) {
                          if (nuevoValor == null) return;
                          actualizarTipo(() {
                            tipoSeleccionado = nuevoValor;
                          });
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final monto = double.tryParse(importe) ?? 0.0;
                if (descripcion.trim().isNotEmpty && monto.isFinite && monto > 0) {
                  context.read<MovimientoCubit>().agregarMovimiento(
                    descripcion.trim(),
                    monto,
                    tipoSeleccionado,
                  );
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }
}
