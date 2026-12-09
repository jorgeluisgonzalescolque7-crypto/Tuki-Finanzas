// lib/models/movimiento.dart

class Movimiento {
  final String id;
  final String descripcion;
  final double monto;
  final String tipo; // 'GASTO' o 'INGRESO'
  final String cuentaId;
  final String estadoSync; // 'PENDIENTE' o 'SINCRONIZADO'
  final String fechaActualizacion;

  Movimiento({
    required this.id,
    required this.descripcion,
    required this.monto,
    required this.tipo,
    required this.cuentaId,
    required this.estadoSync,
    required this.fechaActualizacion,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'descripcion': descripcion,
      'monto': monto,
      'tipo': tipo,
      'cuentaId': cuentaId,
      'estadoSync': estadoSync,
      'fechaActualizacion': fechaActualizacion,
    };
  }

  factory Movimiento.fromMap(Map<String, dynamic> map) {
    return Movimiento(
      id: map['id'],
      descripcion: map['descripcion'],
      monto: map['monto'],
      tipo: map['tipo'],
      cuentaId: map['cuentaId'],
      estadoSync: map['estadoSync'],
      fechaActualizacion: map['fechaActualizacion'],
    );
  }
}