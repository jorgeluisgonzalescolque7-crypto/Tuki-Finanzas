// lib/screens/active_recall_screen.dart

import 'package:material_ui/material_ui.dart';

class ActiveRecallScreen extends StatefulWidget {
  const ActiveRecallScreen({super.key});

  @override
  State<ActiveRecallScreen> createState() => _ActiveRecallScreenState();
}

class _ActiveRecallScreenState extends State<ActiveRecallScreen> {
  final List<Map<String, String>> _tarjetas = [
    {
      'pregunta': '¿Qué es un gasto hormiga?',
      'respuesta': 'Pequeños gastos diarios que parecen insignificantes pero suman mucho al mes.'
    },
    {
      'pregunta': '¿Cuál es la regla del 50/30/20?',
      'respuesta': '50% necesidades, 30% gustos y 20% ahorro.'
    },
    {
      'pregunta': '¿Qué significa estar en "flujo de caja negativo"?',
      'respuesta': 'Que tus gastos son mayores a tus ingresos en un período.'
    },
  ];

  int _indexActual = 0;
  final TextEditingController _controller = TextEditingController();
  bool _revelado = false;

  void _siguienteTarjeta() {
    setState(() {
      _indexActual = (_indexActual + 1) % _tarjetas.length;
      _revelado = false;
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tarjetaActual = _tarjetas[_indexActual];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Recall - Tuki'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              'Pon a prueba tus conocimientos financieros',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 32),
            
            // Tarjeta de Pregunta
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2B3139),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFFCD535), width: 1),
              ),
              child: Column(
                children: [
                  const Icon(Icons.psychology, color: Color(0xFFFCD535), size: 40),
                  const SizedBox(height: 16),
                  Text(
                    tarjetaActual['pregunta']!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Input para que el usuario escriba
            TextField(
              controller: _controller,
              enabled: !_revelado,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Escribe tu respuesta',
                labelStyle: TextStyle(color: Colors.grey),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Renderizado Condicional
            if (!_revelado)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      setState(() => _revelado = true);
                    }
                  },
                  child: const Text('Revelar Respuesta'),
                ),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0ECB81).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF0ECB81)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Respuesta correcta:', style: TextStyle(color: Color(0xFF0ECB81), fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(tarjetaActual['respuesta']!, style: const TextStyle(color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // LOS 3 BOTONES
              const Text('¿Qué tal te fue?', style: TextStyle(color: Colors.grey, fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildRatingButton('Olvidado', Colors.red.shade700),
                  _buildRatingButton('Bien', Colors.amber.shade700),
                  _buildRatingButton('Fácil', Colors.green.shade700),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRatingButton(String text, Color color) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      onPressed: _siguienteTarjeta,
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}