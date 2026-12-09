// lib/models/cuenta.dart

class Cuenta {
  final String id;
  final String nombre;
  final double saldo;
  final String estadoSync; // 'PENDIENTE' o 'SINCRONIZADO'
  final String fechaActualizacion;

  Cuenta({
    required this.id,
    required this.nombre,
    required this.saldo,
    required this.estadoSync,
    required this.fechaActualizacion,
  });

  // Convertir el objeto a un Map para guardarlo en SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'saldo': saldo,
      'estadoSync': estadoSync,
      'fechaActualizacion': fechaActualizacion,
    };
  }

  // Crear el objeto desde un Map (leer de SQLite)
  factory Cuenta.fromMap(Map<String, dynamic> map) {
    return Cuenta(
      id: map['id'],
      nombre: map['nombre'],
      saldo: map['saldo'],
      estadoSync: map['estadoSync'],
      fechaActualizacion: map['fechaActualizacion'],
    );
  }
}