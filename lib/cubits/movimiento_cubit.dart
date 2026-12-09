// lib/cubits/movimiento_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'movimiento_state.dart';
import '../models/movimiento.dart';
import '../data/database_helper.dart';

class MovimientoCubit extends Cubit<MovimientoState> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _uuid = const Uuid();

  MovimientoCubit() : super(const MovimientoState());

  // 1. EVENTO: Cargar movimientos (READ)
  Future<void> cargarMovimientos() async {
    emit(state.copyWith(isLoading: true));
    try {
      final movimientos = await _dbHelper.obtenerMovimientos();
      emit(state.copyWith(movimientos: movimientos, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  // 2. EVENTO: Agregar movimiento (CREATE)
  Future<void> agregarMovimiento(String descripcion, double monto, String tipo) async {
    emit(state.copyWith(isLoading: true));
    try {
      final nuevoMovimiento = Movimiento(
        id: _uuid.v4(), // Genera un ID único
        descripcion: descripcion,
        monto: monto,
        tipo: tipo,
        cuentaId: 'cuenta_1', // Por defecto
        estadoSync: 'PENDIENTE', // <--- CLAVE OFFLINE-FIRST
        fechaActualizacion: DateTime.now().toIso8601String(),
      );

      await _dbHelper.insertarMovimiento(nuevoMovimiento);
      await cargarMovimientos(); // Recarga la lista automáticamente
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  // 3. EVENTO: Eliminar movimiento (DELETE)
  Future<void> eliminarMovimiento(String id) async {
    try {
      await _dbHelper.eliminarMovimiento(id);
      await cargarMovimientos(); // Recarga la lista
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

    // EVENTO: Sincronizar movimientos simulando recuperación de internet
  Future<void> sincronizarMovimientos() async {
    emit(state.copyWith(isLoading: true));
    try {
      await _dbHelper.sincronizarTodo();
      await cargarMovimientos(); // Recarga la lista para mostrar el cambio en la UI
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}