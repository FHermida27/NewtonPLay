import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../navBar/navbar.dart';
import '../models/escenario.dart';
import '../services/escenarioService.dart';
import '../services/api_service.dart';
import '../services/authContext.dart';

class Movimientocircular {
  double masa;
  double radio;
  double velocidad;

  Movimientocircular({
    required this.masa,
    required this.radio,
    required this.velocidad,
  });

  double calcularFuerzaCentripeta() {
    if (radio == 0) return 0;
    return (masa * velocidad * velocidad) / radio;
  }
}

class MovimientoCircular extends StatefulWidget {
  const MovimientoCircular({super.key});

  @override
  State<MovimientoCircular> createState() => _MovimientoCircularState();
}

class _MovimientoCircularState extends State<MovimientoCircular>
    with SingleTickerProviderStateMixin {
  final EscenarioService _service = EscenarioService();
  final ApiService _apiService = ApiService();
  Escenario? escenarioData;

  double masa = 1.0;
  double radio = 1.0;
  double velocidad = 1.0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _loadEscenario();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadEscenario() async {
    final data = await _service.getEscenarioById(3);
    setState(() => escenarioData = data);
  }

  Future<void> _actualizarProgreso() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final userId = auth.userId!;
      final progreso = await _apiService.getProgresoPorUsuario(userId);

      int completados =
          int.tryParse(progreso['escenarios_completados'].toString()) ?? 0;
      double porcentaje =
          double.tryParse(progreso['porcentaje_avance'].toString()) ?? 0.0;

      if (completados < 3) {
        completados = 3;
        porcentaje = (completados / 7) * 100; // hay 7 escenarios en total

        await _apiService.actualizarProgreso(userId, completados, porcentaje);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✅ Escenario completado. Progreso actualizado."),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true); // recarga menú de escenarios
        }
      }
    } catch (e) {
      debugPrint("⚠️ Error al actualizar progreso: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error al actualizar el progreso."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final movimiento = Movimientocircular(
      masa: masa,
      radio: radio,
      velocidad: velocidad,
    );
    final fuerza = movimiento.calcularFuerzaCentripeta();

    // Ajuste dinámico de duración según la velocidad
    _controller.duration = Duration(
      milliseconds: (4000 ~/ velocidad.clamp(0.1, 5)),
    );

    return Scaffold(
      appBar: const NavBar(currentRoute: "/escenario3"),
      body:
          escenarioData == null
              ? const Center(child: CircularProgressIndicator())
              : LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              escenarioData!.nombre,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              escenarioData!.descripcion,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 300,
                              child: Center(
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Container(
                                      width: 250,
                                      height: 250,
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade100,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          "F = ${fuerza.toStringAsFixed(2)} N",
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    AnimatedBuilder(
                                      animation: _controller,
                                      builder: (context, child) {
                                        final angle =
                                            _controller.value * 2 * pi;
                                        final offsetX = 100 * cos(angle);
                                        final offsetY = 100 * sin(angle);
                                        return Transform.translate(
                                          offset: Offset(offsetX, offsetY),
                                          child: child,
                                        );
                                      },
                                      child: Container(
                                        width: 30,
                                        height: 30,
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            _slider("Masa (kg)", masa, 0.1, 10, (v) {
                              setState(() => masa = v);
                            }),
                            _slider("Radio (m)", radio, 0.1, 10, (v) {
                              setState(() => radio = v);
                            }),
                            _slider("Velocidad (m/s)", velocidad, 0.1, 5, (v) {
                              setState(() => velocidad = v);
                            }),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  masa = 1.0;
                                  radio = 1.0;
                                  velocidad = 1.0;
                                });
                              },
                              child: const Text("Restablecer valores"),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _actualizarProgreso,
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text("Finalizar Simulación"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _explicacionFuerza(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label: ${value.toStringAsFixed(2)}"),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: ((max - min) * 10).toInt(),
          label: value.toStringAsFixed(2),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _explicacionFuerza() {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "📘 Explicación:",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            "La fuerza centrípeta es la fuerza que mantiene un objeto en movimiento circular, "
            "dirigida siempre hacia el centro del círculo.",
            style: TextStyle(fontSize: 16),
          ),
          SizedBox(height: 10),
          Text(
            "Fórmula utilizada:",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          Text(
            "F = (m * v²) / r",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Donde:\n"
            "• F = Fuerza centrípeta (N)\n"
            "• m = Masa (kg)\n"
            "• v = Velocidad (m/s)\n"
            "• r = Radio del movimiento (m)",
            style: TextStyle(fontSize: 15),
          ),
        ],
      ),
    );
  }
}
