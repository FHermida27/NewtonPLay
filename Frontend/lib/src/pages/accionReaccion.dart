import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../navBar/navBar.dart';
import '../models/escenario.dart';
import '../services/escenarioService.dart';
import '../services/api_service.dart';
import '../services/authContext.dart';

class AccionReaccionPage extends StatefulWidget {
  const AccionReaccionPage({super.key});

  @override
  State<AccionReaccionPage> createState() => _AccionReaccionPageState();
}

class _AccionReaccionPageState extends State<AccionReaccionPage> {
  double masa1 = 4.0;
  double masa2 = 4.0;
  double velocidad1 = 4.0;
  double velocidad2 = -2.0;

  double pos1 = 0.5;
  double pos2 = 4.5;
  final double radio1 = 0.18;
  final double radio2 = 0.18;

  double escala = 60.0;
  Timer? _timer;
  final double _dt = 0.03;
  double restitucion = 0.98;
  double friccion = 0.02;
  bool running = false; // 🔹 Controla si ya inició una simulación

  final EscenarioService _service = EscenarioService();
  final ApiService _apiService = ApiService();
  Escenario? escenarioData;

  @override
  void initState() {
    super.initState();
    _loadEscenario();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadEscenario() async {
    final data = await _service.getEscenarioById(5);
    setState(() => escenarioData = data);
  }

  void startSimulacion() {
    _timer?.cancel();
    pos1 = 0.5;
    pos2 = 4.5;
    running = true; // 🔹 Ya se ha iniciado una simulación

    if (escenarioData != null) {
      _service.registrarSimulacion(escenarioData!, {
        "masa1": masa1,
        "masa2": masa2,
        "velocidad1": velocidad1,
        "velocidad2": velocidad2,
      });
    }

    _timer = Timer.periodic(Duration(milliseconds: (_dt * 1000).round()), (t) {
      _stepPhysics();
    });

    setState(() {});
  }

  void stopSimulacion() {
    _timer?.cancel();
    running = false;
  }

  void resetSimulacion() {
    stopSimulacion();
    setState(() {
      masa1 = 4.0;
      masa2 = 4.0;
      velocidad1 = 4.0;
      velocidad2 = -2.0;
      pos1 = 0.5;
      pos2 = 4.5;
    });
  }

  void _stepPhysics() {
    // Actualizar velocidades por fricción
    velocidad1 *= (1 - friccion);
    velocidad2 *= (1 - friccion);

    // Mover posiciones
    pos1 += velocidad1 * _dt;
    pos2 += velocidad2 * _dt;

    final double minDist = radio1 + radio2;
    final double distancia = (pos2 - pos1).abs();

    // --- Colisión entre bolas ---
    if (distancia <= minDist) {
      final double m1 = masa1;
      final double m2 = masa2;
      final double u1 = velocidad1;
      final double u2 = velocidad2;

      // Velocidades después del choque elástico 1D
      double v1 = ((m1 - m2) * u1 + 2 * m2 * u2) / (m1 + m2);
      double v2 = ((m2 - m1) * u2 + 2 * m1 * u1) / (m1 + m2);

      v1 *= restitucion;
      v2 *= restitucion;

      final double overlap = minDist - distancia;
      if (overlap > 0) {
        final double push1 = overlap * (m2 / (m1 + m2));
        final double push2 = overlap * (m1 / (m1 + m2));
        if (pos2 > pos1) {
          pos1 -= push1;
          pos2 += push2;
        } else {
          pos1 += push1;
          pos2 -= push2;
        }
      }

      setState(() {
        velocidad1 = v1;
        velocidad2 = v2;
      });
    }

    // --- Colisiones con bordes ---
    double maxX = 6.0;
    if (pos1 - radio1 <= 0 && velocidad1 < 0) {
      pos1 = radio1;
      velocidad1 = -velocidad1 * restitucion;
    }
    if (pos1 + radio1 >= maxX && velocidad1 > 0) {
      pos1 = maxX - radio1;
      velocidad1 = -velocidad1 * restitucion;
    }

    if (pos2 - radio2 <= 0 && velocidad2 < 0) {
      pos2 = radio2;
      velocidad2 = -velocidad2 * restitucion;
    }
    if (pos2 + radio2 >= maxX && velocidad2 > 0) {
      pos2 = maxX - radio2;
      velocidad2 = -velocidad2 * restitucion;
    }

    if (velocidad1.abs() < 1e-3 && velocidad2.abs() < 1e-3) {
      stopSimulacion();
    } else {
      setState(() {});
    }
  }

  // 🔹 Método para actualizar progreso
  Future<void> _actualizarProgreso() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final userId = auth.userId!;
      final progreso = await _apiService.getProgresoPorUsuario(userId);

      int completados =
          int.tryParse(progreso['escenarios_completados'].toString()) ?? 0;
      double porcentaje =
          double.tryParse(progreso['porcentaje_avance'].toString()) ?? 0.0;

      if (completados < 5) {
        completados = 5;
        porcentaje = (completados / 7) * 100;

        await _apiService.actualizarProgreso(userId, completados, porcentaje);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "✅ Escenario completado. Progreso actualizado correctamente.",
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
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

  double _metersToPx(double meters) => meters * escala;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(currentRoute: "/escenario5"),
      body:
          escenarioData == null
              ? const Center(child: CircularProgressIndicator())
              : LayoutBuilder(
                builder: (context, constraints) {
                  final bool isWide = constraints.maxWidth > 900;
                  final double leftWidth =
                      isWide
                          ? constraints.maxWidth * 0.35
                          : constraints.maxWidth;
                  final double rightWidth =
                      isWide
                          ? constraints.maxWidth * 0.65
                          : constraints.maxWidth;
                  escala = max(40.0, rightWidth / 6.5);

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 20),
                        isWide
                            ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: leftWidth,
                                  child: _buildControles(),
                                ),
                                const SizedBox(width: 20),
                                Expanded(child: _buildSimulacion(rightWidth)),
                              ],
                            )
                            : Column(
                              children: [
                                _buildControles(),
                                const SizedBox(height: 20),
                                _buildSimulacion(rightWidth),
                              ],
                            ),
                        const SizedBox(height: 16),
                        _buildExplicacion(),
                      ],
                    ),
                  );
                },
              ),
    );
  }

  Widget _buildControles() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Configuración de las bolas",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        _slider("Masa bola 1 (kg)", masa1, 0.5, 10, (v) {
          if (!running) setState(() => masa1 = v);
        }),
        _slider("Masa bola 2 (kg)", masa2, 0.5, 10, (v) {
          if (!running) setState(() => masa2 = v);
        }),
        _slider("Velocidad bola 1 (m/s) →", velocidad1, -8, 12, (v) {
          if (!running) setState(() => velocidad1 = v);
        }),
        _slider("Velocidad bola 2 (m/s) ←", velocidad2, -12, 8, (v) {
          if (!running) setState(() => velocidad2 = v);
        }),
        const SizedBox(height: 12),
        Row(
          children: [
            ElevatedButton(
              onPressed: running ? null : startSimulacion,
              child: const Text("Iniciar"),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: resetSimulacion,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              child: const Text("Reiniciar"),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: stopSimulacion,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text("Detener"),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 🔹 Solo mostrar el botón de finalizar si ya simuló al menos una vez
        if (running)
          ElevatedButton.icon(
            onPressed: _actualizarProgreso,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text("Finalizar Simulación"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
          ),
      ],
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
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }

  Widget _buildSimulacion(double width) {
    final double offset = 20;
    final double x1 = offset + _metersToPx(pos1);
    final double x2 = offset + _metersToPx(pos2);
    final double r1 = radio1 * escala;
    final double r2 = radio2 * escala;

    return Container(
      height: 320,
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Stack(
        children: [
          Positioned(
            left: x1 - r1,
            top: 120,
            child: _bola(r1, Colors.white, "1"),
          ),
          Positioned(
            left: x2 - r2,
            top: 120,
            child: _bola(r2, Colors.red, "2"),
          ),
        ],
      ),
    );
  }

  Widget _bola(double diam, Color color, String label) {
    return Container(
      width: diam,
      height: diam,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Colors.white, color],
          center: const Alignment(-0.3, -0.6),
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 4)),
        ],
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildExplicacion() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "📘 Explicación y fórmulas",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            "Las bolas rebotan entre sí y contra los bordes del tablero conservando el momento y la energía cinética en un choque elástico 1D.",
          ),
          SizedBox(height: 6),
          Text(
            "Fórmulas:\n"
            "v1' = ((m1 - m2)*v1 + 2*m2*v2) / (m1 + m2)\n"
            "v2' = ((m2 - m1)*v2 + 2*m1*v1) / (m1 + m2)\n"
            "Además se aplica un coeficiente de restitución y una fricción pequeña para simular pérdida de energía realista.",
          ),
        ],
      ),
    );
  }
}
