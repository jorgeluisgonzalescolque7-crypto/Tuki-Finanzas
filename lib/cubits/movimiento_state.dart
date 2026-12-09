// lib/cubits/movimiento_state.dart
import '../models/movimiento.dart';

class MovimientoState {
  final List<Movimiento> movimientos;
  final bool isLoading;
  final String? errorMessage;

  const MovimientoState({
    this.movimientos = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  // Método para crear un nuevo estado fácilmente
  MovimientoState copyWith({
    List<Movimiento>? movimientos,
    bool? isLoading,
    String? errorMessage,
  }) {
    return MovimientoState(
      movimientos: movimientos ?? this.movimientos,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}