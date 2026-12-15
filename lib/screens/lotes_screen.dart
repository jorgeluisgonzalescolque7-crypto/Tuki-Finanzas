import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/lote_cubit.dart';

class LotesScreen extends StatefulWidget {
  const LotesScreen({super.key});
  @override
  State<LotesScreen> createState() => _LotesScreenState();
}

class _LotesScreenState extends State<LotesScreen> {
  int toques = 0;

  @override
  void dispose() {
    debugPrint('Tuki: vista de lotes desmontada.');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tuki · Lotes')),
      body: SafeArea(
        child: BlocBuilder<LoteCubit, LoteEstado>(
          builder: (context, lote) {
            final n = lote.filas.length;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: n + 1,
              itemBuilder: (context, i) {
                if (i > 0) {
                  final fila = lote.filas[n - i];
                  return ListTile(
                    title: Text(fila.concepto),
                    subtitle: Text('Bs ${(fila.centavos / 100).toStringAsFixed(2)}'),
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Simulación temporal · 5.000 ventas agrícolas'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: lote.ocupado ? null : context.read<LoteCubit>().procesar,
                      child: const Text('Simular procesamiento masivo de lotes'),
                    ),
                    const SizedBox(height: 12),
                    if (lote.ocupado || n > 0)
                      LinearProgressIndicator(value: n == 0 ? null : n / (5000 - lote.rechazados)),
                    const SizedBox(height: 8),
                    Text('Insertados: $n  ·  Descartados: ${lote.rechazados}'),
                    if (lote.error != null) Text(lote.error!),
                    if (!lote.ocupado && n > 0)
                      Text('Finalizado · Bs ${(lote.total / 100).toStringAsFixed(2)}'),
                    OutlinedButton(
                      onPressed: () => setState(() => toques++),
                      child: Text('Probar respuesta · $toques toques'),
                    ),
                    BlocBuilder<RedCubit, String>(
                      builder: (context, red) {
                        final reintentar = red.isNotEmpty && red != RedCubit.espera && red != RedCubit.exito;
                        return Column(children: [
                          if (red.isNotEmpty) Text(red),
                          TextButton(
                            onPressed: red == RedCubit.espera ? null :
                                () => context.read<RedCubit>().conectar(fallo: !reintentar),
                            child: Text(reintentar ? 'Reintentar' : 'Simular fallo de red'),
                          ),
                        ]);
                      },
                    ),
                    const Divider(),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
