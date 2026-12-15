import 'dart:async';
// lib/cubits/movimiento_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'movimiento_state.dart';
import '../models/movimiento.dart';
import '../data/database_helper.dart';

class MovimientoCubit extends Cubit<MovimientoState> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final _uuid = const Uuid();

  late final StreamSubscription<void> _suscripcion;
  int _revision = 0;

  MovimientoCubit() : super(const MovimientoState()) {
    _suscripcion = _dbHelper.cambios.listen((_) => cargarMovimientos());
    cargarMovimientos();
  }

  @override
  Future<void> close() async {
    await _suscripcion.cancel();
    await super.close();
  }

  // 1. EVENTO: Cargar movimientos (READ)
  Future<void> cargarMovimientos() async {
    final revision = ++_revision;
    if (isClosed) return;
    if (state.movimientos.isEmpty) emit(state.copyWith(isLoading: true));
    try {
      final movimientos = await _dbHelper.obtenerMovimientos();
      if (isClosed || revision != _revision) return;
      emit(state.copyWith(movimientos: movimientos, isLoading: false));
    } catch (e) {
      if (isClosed || revision != _revision) return;
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  // 2. EVENTO: Agregar movimiento (CREATE)
  Future<void> agregarMovimiento(String descripcion, double monto, String tipo) async {
    if (isClosed) return;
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
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  // 3. EVENTO: Eliminar movimiento (DELETE)
  Future<void> eliminarMovimiento(String id) async {
    try {
      await _dbHelper.eliminarMovimiento(id);
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

    // EVENTO: Sincronizar movimientos simulando recuperación de internet
  Future<void> sincronizarMovimientos() async {
    if (isClosed) return;
    try {
      await _dbHelper.sincronizarTodo();
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}