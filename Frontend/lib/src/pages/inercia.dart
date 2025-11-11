import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:math' as math;
import '../navBar/navbar.dart';
import '../models/escenario.dart';
import '../services/escenarioService.dart';
import '../services/progresoService.dart';
import 'package:provider/provider.dart';
import '../services/authContext.dart';

class InerciaPage extends StatefulWidget {
  const InerciaPage({super.key});

  @override
  State<InerciaPage> createState() => _InerciaPageState();
}

class _InerciaPageState extends State<InerciaPage> {
  final TextEditingController _forceController = TextEditingController();
  bool frictionActive = true;
  bool showFilters = false;
  bool simulationStarted = false; // 🔹 Controla si ya se inició una simulación
  String result = "Aquí aparecerá el resultado de la simulación.";

  // Variables físicas
  double mass = 5.0;
  double velocity = 0.0;
  double frictionCoef = 0.3;
  double angle = 0.0;
  Timer? _timer;

  double lastFrictionForce = 0.0;
  double lastNetForce = 0.0;

  final EscenarioService escenarioService = EscenarioService();
  final ProgresoService progresoService = ProgresoService();
  Escenario? escenarioData;

  @override
  void initState() {
    super.initState();
    _loadEscenario();
  }

  Future<void> _loadEscenario() async {
    final data = await escenarioService.getEscenarioById(1);
    setState(() => escenarioData = data);
  }

  void startSimulation() {
    _timer?.cancel();

    final double? force = double.tryParse(_forceController.text);
    if (force == null) {
      setState(() {
        result = "Por favor, ingresa una fuerza válida.";
        velocity = 0;
      });
      return;
    }

    setState(() {
      simulationStarted = true; // ✅ Marca que ya inició al menos una vez
      lastFrictionForce = frictionActive ? frictionCoef * mass * 9.8 : 0.0;
      double netForce = force - lastFrictionForce;
      lastNetForce = netForce;
      if (netForce < 0) netForce = 0;
      velocity = netForce / mass;

      if (force == 0) {
        result = "El objeto permanece en reposo (Primera Ley).";
        velocity = 0;
      } else if (frictionActive && lastNetForce <= 0) {
        result = "La fuerza aplicada es insuficiente para vencer la fricción.";
        velocity = 0;
      } else if (frictionActive) {
        result =
            "Con fricción activa, el objeto se moverá y se frenará gradualmente.";
      } else {
        result = "Sin fricción, el objeto seguirá moviéndose indefinidamente.";
      }

      // Animación
      _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
        setState(() {
          angle += velocity * 0.02;
          if (angle > 2 * math.pi) angle -= 2 * math.pi;

          if (frictionActive && velocity > 0) {
            velocity -= frictionCoef * 0.01;
            if (velocity <= 0) {
              velocity = 0;
              result = "El objeto se detuvo por la fricción.";
              _timer?.cancel();
            }
          }
        });
      });
    });
  }

  // ✅ Nueva función: actualizar progreso manualmente
  Future<void> _actualizarProgreso() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final userId = auth.userId!;
      await progresoService.actualizarProgreso(userId, 1, 16.66);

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
    } catch (e) {
      debugPrint("⚠️ Error al actualizar progreso: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error al actualizar el progreso."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _forceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double previewForce = double.tryParse(_forceController.text) ?? 0.0;
    final double previewFriction =
        frictionActive ? frictionCoef * mass * 9.8 : 0.0;
    final double previewNet = previewForce - previewFriction;

    return Scaffold(
      appBar: const NavBar(currentRoute: "/escenario1"),
      body:
          escenarioData == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      escenarioData!.nombre,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.lora(
                        fontSize: 20,
                        color: const Color.fromARGB(255, 66, 135, 253),
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    Text(
                      escenarioData!.descripcion,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 11,
                        color: const Color.fromARGB(255, 92, 105, 131),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Columna izquierda
                        Expanded(
                          flex: 1,
                          child: Column(
                            children: [
                              TextField(
                                controller: _forceController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: "Fuerza aplicada (N)",
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 15),
                              ElevatedButton(
                                onPressed: startSimulation,
                                child: const Text("Iniciar Simulación"),
                              ),
                              const SizedBox(height: 10),

                              // 🔹 Solo aparece si ya inició una simulación
                              if (simulationStarted)
                                ElevatedButton.icon(
                                  onPressed: _actualizarProgreso,
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: const Text("Finalizar Simulación"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),

                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Fricción activa"),
                                  Switch(
                                    value: frictionActive,
                                    onChanged: (value) {
                                      setState(() {
                                        frictionActive = value;
                                        if (!frictionActive && velocity > 0) {
                                          startSimulation();
                                        } else {
                                          _timer?.cancel();
                                        }
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Más filtros"),
                                  Switch(
                                    value: showFilters,
                                    onChanged: (value) {
                                      setState(() => showFilters = value);
                                    },
                                  ),
                                ],
                              ),
                              if (showFilters) ...[
                                const SizedBox(height: 15),
                                TextField(
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: "Masa (kg)",
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (val) {
                                    final newMass = double.tryParse(val);
                                    if (newMass != null && newMass > 0) {
                                      setState(() => mass = newMass);
                                    }
                                  },
                                ),
                                const SizedBox(height: 15),
                                TextField(
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: "Coef. de fricción",
                                    border: OutlineInputBorder(),
                                  ),
                                  onChanged: (val) {
                                    final newCoef = double.tryParse(val);
                                    if (newCoef == null || newCoef == 0) {
                                      setState(() => frictionCoef = 0.40);
                                    } else if (newCoef > 0) {
                                      setState(() => frictionCoef = newCoef);
                                    }
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(width: 15),

                        // Columna central (pista circular)
                        Expanded(
                          flex: 2,
                          child: Container(
                            height: 300,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.black, width: 2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final size = Size(
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                );
                                return CustomPaint(
                                  size: size,
                                  painter: CircularTrackPainter(angle),
                                );
                              },
                            ),
                          ),
                        ),

                        const SizedBox(width: 15),

                        // Columna derecha (datos)
                        Expanded(
                          flex: 1,
                          child: Column(
                            children: [
                              _infoBox(
                                "Masa (kg)",
                                mass.toStringAsFixed(2),
                                Colors.blue,
                              ),
                              const SizedBox(height: 10),
                              _infoBox(
                                "Velocidad (m/s)",
                                velocity.toStringAsFixed(2),
                                Colors.green,
                              ),
                              const SizedBox(height: 10),
                              _infoBox(
                                "Coef. Fricción",
                                frictionCoef.toStringAsFixed(2),
                                Colors.redAccent,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                result,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Explicación / Fórmulas
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        border: Border.all(color: Colors.blueAccent),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Builder(
                        builder: (context) {
                          final double frictionForce = previewFriction;
                          final double netForce = previewNet;
                          String explanation =
                              "Fórmulas:\n- Fuerza de fricción ≈ μ * m * g\n- Fuerza neta = F_aplicada - Fuerza_fricción\n\n";
                          explanation +=
                              "Cálculo actual:\nFuerza aplicada = ${previewForce.toStringAsFixed(2)} N\nFricción ≈ ${frictionCoef.toStringAsFixed(2)} * ${mass.toStringAsFixed(2)} * 9.8 = ${frictionForce.toStringAsFixed(2)} N\n\n";
                          if (previewForce == 0) {
                            explanation +=
                                "👉 Ingresa una fuerza aplicada para ver si el objeto se mueve.";
                          } else if (netForce <= 0) {
                            explanation +=
                                "Fuerza neta = ${previewForce.toStringAsFixed(2)} - ${frictionForce.toStringAsFixed(2)} = ${netForce.toStringAsFixed(2)} N → ❌ La fuerza es insuficiente para mover el objeto.";
                          } else {
                            explanation +=
                                "Fuerza neta = ${previewForce.toStringAsFixed(2)} - ${frictionForce.toStringAsFixed(2)} = ${netForce.toStringAsFixed(2)} N → ✅ La fuerza es suficiente; el objeto se moverá con aceleración a = Fnet / m.";
                          }
                          return Text(
                            explanation,
                            style: const TextStyle(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
    );
  }

  Widget _infoBox(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }
}

/// Painter que dibuja la pista circular y el objeto móvil
class CircularTrackPainter extends CustomPainter {
  final double angle;
  CircularTrackPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final paintTrack =
        Paint()
          ..color = Colors.grey.shade300
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6;

    final paintObject =
        Paint()
          ..color = Colors.blue
          ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 30;

    canvas.drawCircle(center, radius, paintTrack);

    final double x = center.dx + radius * math.cos(angle);
    final double y = center.dy + radius * math.sin(angle);

    const double w = 24;
    const double h = 14;
    final rect = Rect.fromCenter(center: Offset(x, y), width: w, height: h);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(4));

    final double rotation = angle + math.pi / 2;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rotation);
    canvas.translate(-x, -y);
    canvas.drawRRect(rrect, paintObject);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CircularTrackPainter oldDelegate) =>
      oldDelegate.angle != angle;
}
