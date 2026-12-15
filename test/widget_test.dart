import 'package:flutter_test/flutter_test.dart';
import 'package:tuki_app/cubits/lote_cubit.dart';

void main() {
  test('Separa filas inválidas sin perder las válidas', () {
    final lote = validarLote('[null,{},{"concepto":" ","centavos":5},'
        '{"concepto":"Uva","centavos":100},{"concepto":"Pera","centavos":-5}]');
    expect(lote.rechazados, 4);
    expect(lote.filas.single.concepto, 'Uva');
    expect(lote.total, 100);
  });

  test('El lote tiene 4900 filas, 100 descartes y total exacto', () {
    final resultado = generarLote();
    expect(resultado.filas, hasLength(4900));
    expect(resultado.rechazados, 100);
    expect(resultado.total, 6125000);
  });

  test('El timeout se recupera con un reintento', () async {
    final red = RedCubit();
    addTearDown(red.close);
    await red.conectar(fallo: true);
    expect(red.state, contains('Tiempo agotado'));
    await red.conectar(fallo: false);
    expect(red.state, RedCubit.exito);
  });

  test('Publica 49 bloques y evita dos cargas simultáneas', () async {
    final servicio = LoteCubit();
    addTearDown(servicio.close);
    final conteos = <int>[];
    final sub = servicio.stream.listen((e) {
      if (e.ocupado && e.filas.isNotEmpty) conteos.add(e.filas.length);
    });
    addTearDown(sub.cancel);
    await Future.wait([servicio.procesar(), servicio.procesar()]);
    await Future<void>.delayed(Duration.zero);
    expect(conteos, List.generate(49, (i) => (i + 1) * 100));
    expect(servicio.state.ocupado, isFalse);
    expect(servicio.state.filas, hasLength(4900));
  });

  test('Cerrar durante la carga impide nuevas emisiones', () async {
    final servicio = LoteCubit();
    final tarea = servicio.procesar();
    await servicio.close();
    await tarea;
    expect(servicio.isClosed, isTrue);
    expect(servicio.state.filas, isEmpty);
  });
}
