import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_bloc/flutter_bloc.dart';

typedef Fila = ({String concepto, int centavos});
typedef Resultado = ({List<Fila> filas, int rechazados, int total});

Resultado validarLote(String json) {
  final filas = <Fila>[];
  var rechazados = 0;
  var total = 0;
  for (final item in jsonDecode(json) as List) {
    if (item case {'concepto': String texto, 'centavos': int importe}) {
      if (texto.trim().isNotEmpty && importe > 0) {
        filas.add((concepto: texto.trim(), centavos: importe));
        total += importe;
        continue;
      }
    }
    rechazados++;
  }
  return (filas: List.unmodifiable(filas), rechazados: rechazados, total: total);
}

Resultado generarLote() {
  final datos = List.generate(5000, (index) {
    final id = index + 1;
    return {
      'concepto': id % 100 == 0 ? '' : 'Venta de fruta · lote $id',
      'centavos': id % 100 == 50 ? -100 : 1000 + id % 500,
    };
  });
  return validarLote(jsonEncode(datos));
}

class LoteEstado {
  const LoteEstado({this.filas = const [], this.rechazados = 0,
    this.total = 0, this.ocupado = false, this.error});
  final List<Fila> filas;
  final int rechazados;
  final int total;
  final bool ocupado;
  final String? error;
}

// El Cubit vive por encima de la navegación. Los registros son temporales.
class LoteCubit extends Cubit<LoteEstado> {
  LoteCubit() : super(const LoteEstado());

  Future<void> procesar() async {
    if (isClosed || state.ocupado) return;
    emit(const LoteEstado(ocupado: true));
    try {
      final resultado = await Isolate.run(generarLote);
      final buffer = <Fila>[];
      for (var inicio = 0; inicio < resultado.filas.length; inicio += 100) {
        if (isClosed) return;
        // Simula la latencia de escritura de un bloque en el servicio local.
        await Future<void>.delayed(const Duration(milliseconds: 120));
        if (isClosed) return;
        buffer.addAll(resultado.filas.skip(inicio).take(100));
        emit(LoteEstado(filas: List.unmodifiable(buffer), ocupado: true,
            rechazados: resultado.rechazados, total: resultado.total));
      }
      if (!isClosed) {
        emit(LoteEstado(filas: resultado.filas, rechazados: resultado.rechazados,
            total: resultado.total));
      }
    } catch (_) {
      if (!isClosed) emit(const LoteEstado(error: 'Lote interrumpido. Vuelve a procesarlo.'));
    }
  }
}

Future<void> probarRed({required bool fallo}) async {
  await Future<void>.delayed(Duration(milliseconds: fallo ? 2500 : 350))
      .timeout(const Duration(seconds: 2));
}

class RedCubit extends Cubit<String> {
  RedCubit() : super('');
  static const espera = 'Conectando…';
  static const exito = 'Conexión simulada recuperada.';
  Future<void> conectar({required bool fallo}) async {
    if (isClosed || state == espera) return;
    emit(espera);
    try {
      await probarRed(fallo: fallo);
      if (!isClosed) emit(exito);
    } on TimeoutException {
      if (!isClosed) emit('Tiempo agotado. Tus datos locales están a salvo.');
    } on SocketException {
      if (!isClosed) emit('Sin conexión. Comprueba la red.');
    } catch (_) {
      if (!isClosed) emit('No se pudo completar la conexión.');
    }
  }
}
