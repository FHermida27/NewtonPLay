import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../navBar/navbar.dart';
import '../services/api_service.dart';
import '../services/authContext.dart';

class EscenarioPoleas extends StatefulWidget {
  const EscenarioPoleas({super.key});

  @override
  State<EscenarioPoleas> createState() => _EscenarioPoleasState();
}

class _EscenarioPoleasState extends State<EscenarioPoleas>
    with SingleTickerProviderStateMixin {
  double masa1 = 5.0;
  double masa2 = 2.0;
  double aceleracion = 0.0;
  double tension = 0.0;
  bool simulando = false; // 🔹 Controla si ya se ha iniciado la simulación

  double posicionM1 = 0.5; // 0 = arriba, 1 = abajo
  double posicionM2 = 0.5;

  final ApiService _apiService = ApiService();

  void calcularSimulacion() {
    const g = 9.81;
    setState(() {
      aceleracion = ((masa2 - masa1) * g) / (masa1 + masa2);
      tension = (2 * masa1 * masa2 * g) / (masa1 + masa2);
      simulando = true; // 🔹 Marca que la simulación fue iniciada
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      setState(() {
        if (aceleracion > 0) {
          // M2 baja, M1 sube
          posicionM1 = 0.3;
          posicionM2 = 0.7;
        } else if (aceleracion < 0) {
          // M1 baja, M2 sube
          posicionM1 = 0.7;
          posicionM2 = 0.3;
        } else {
          posicionM1 = 0.5;
          posicionM2 = 0.5;
        }
      });
    });
  }

  void reiniciarSimulacion() {
    setState(() {
      simulando = false;
      posicionM1 = 0.5;
      posicionM2 = 0.5;
      aceleracion = 0.0;
      tension = 0.0;
    });
  }

  // 🔹 Método para actualizar progreso en la BD
  Future<void> _actualizarProgreso() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final userId = auth.userId!;
      final progreso = await _apiService.getProgresoPorUsuario(userId);

      int completados =
          int.tryParse(progreso['escenarios_completados'].toString()) ?? 0;
      double porcentaje =
          double.tryParse(progreso['porcentaje_avance'].toString()) ?? 0.0;

      if (completados < 4) {
        completados = 4;
        porcentaje = (completados / 7) * 100;

        await _apiService.actualizarProgreso(userId, completados, porcentaje);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✅ Escenario completado. Progreso actualizado."),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(currentRoute: "/escenario4"),
      backgroundColor: Colors.grey[50],
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "ESCENARIO 4: SISTEMA DE POLEAS VIRTUAL",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Explora las Leyes de Newton en acción con un sistema de poleas interactivo. "
                "Ajusta las masas y observa el movimiento, las fuerzas y la aceleración.",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 30),

              // Sección principal
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔹 ANIMACIÓN DEL SISTEMA
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: 400,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Cuerda
                          Positioned(
                            top: 60,
                            child: Container(
                              height: 2,
                              width: 250,
                              color: Colors.black54,
                            ),
                          ),

                          // Polea
                          Positioned(
                            top: 40,
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.orangeAccent,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.orange.withOpacity(0.5),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Masa izquierda (M1)
                          AnimatedPositioned(
                            duration: const Duration(seconds: 2),
                            curve: Curves.easeInOut,
                            left: 75,
                            top: 100 + (posicionM1 * 180),
                            child: Column(
                              children: [
                                Container(
                                  width: 4,
                                  height: 100,
                                  color: Colors.black54,
                                ),
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: const BoxDecoration(
                                    color: Colors.redAccent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "M₁",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Masa derecha (M2)
                          AnimatedPositioned(
                            duration: const Duration(seconds: 2),
                            curve: Curves.easeInOut,
                            right: 75,
                            top: 100 + (posicionM2 * 180),
                            child: Column(
                              children: [
                                Container(
                                  width: 4,
                                  height: 100,
                                  color: Colors.black54,
                                ),
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: const BoxDecoration(
                                    color: Colors.blueAccent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Text(
                                      "M₂",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Aceleración
                          Positioned(
                            bottom: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blueAccent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "Aceleración: ${aceleracion.toStringAsFixed(2)} m/s²",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(width: 30),

                  // 🔹 CONTROLES
                  Expanded(
                    flex: 1,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "CONTROLES DE SIMULACIÓN",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 10),

                          Text("Masa 1 (M₁): ${masa1.toStringAsFixed(1)} kg"),
                          Slider(
                            value: masa1,
                            min: 1,
                            max: 10,
                            divisions: 18,
                            label: masa1.toStringAsFixed(1),
                            onChanged: (value) {
                              setState(() => masa1 = value);
                            },
                          ),
                          Text("Masa 2 (M₂): ${masa2.toStringAsFixed(1)} kg"),
                          Slider(
                            value: masa2,
                            min: 1,
                            max: 10,
                            divisions: 18,
                            label: masa2.toStringAsFixed(1),
                            onChanged: (value) {
                              setState(() => masa2 = value);
                            },
                          ),
                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ElevatedButton(
                                onPressed: calcularSimulacion,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent,
                                ),
                                child: const Text("Iniciar Simulación"),
                              ),
                              TextButton(
                                onPressed: reiniciarSimulacion,
                                child: const Text("Reiniciar"),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          Text(
                            "Aceleración: ${aceleracion.toStringAsFixed(2)} m/s²",
                          ),
                          Text("Tensión: ${tension.toStringAsFixed(2)} N"),

                          const SizedBox(height: 20),

                          // 🔹 Mostrar botón solo si ya simuló al menos una vez
                          if (simulando)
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
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // 🔹 EXPLICACIÓN
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ENTENDIENDO LOS SISTEMAS DE POLEAS",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Un sistema de poleas simple es una aplicación clásica de la Segunda Ley de Newton, F = ma.\n\n"
                      "En un sistema de poleas ideal (sin fricción y con masas de cuerda y polea despreciables), "
                      "la aceleración (a) del sistema y la tensión (T) en la cuerda se pueden derivar del análisis de las fuerzas que actúan sobre cada masa.\n\n"
                      "La aceleración del sistema se calcula como:",
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                    SizedBox(height: 12),
                    SelectableText(
                      "a = (M₂ - M₁)g / (M₁ + M₂)",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Y la tensión en la cuerda como:",
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                    SizedBox(height: 8),
                    SelectableText(
                      "T = (2M₁M₂g) / (M₁ + M₂)",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Donde 'g' es la aceleración de la gravedad (≈ 9.81 m/s²). "
                      "Al ajustar las masas, puedes observar cómo cambia la aceleración y la tensión, "
                      "demostrando directamente la relación entre fuerza, masa y aceleración.",
                      style: TextStyle(fontSize: 15, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
