import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../navBar/navbar.dart';
import 'dart:async';
import '../models/escenario.dart';
import '../services/escenarioService.dart';
import '../services/api_service.dart';
import '../services/authContext.dart';

class FuerzaPage extends StatefulWidget {
  const FuerzaPage({super.key});

  @override
  State<FuerzaPage> createState() => _FuerzaState();
}

class _FuerzaState extends State<FuerzaPage> {
  String _selectedOption = "Fuerza";
  final TextEditingController _massController = TextEditingController();
  final TextEditingController _accelerationController = TextEditingController();
  final TextEditingController _forceController = TextEditingController();

  String _result = "Aquí aparecerá el resultado.";
  double _position = 0;
  double _velocity = 0;
  double _maxDistance = 0;
  bool simulationStarted = false; // ✅ Nuevo
  Timer? _timer;

  final EscenarioService escenarioService = EscenarioService();
  final ApiService apiService = ApiService();
  Escenario? escenarioData;

  @override
  void initState() {
    super.initState();
    _loadEscenario();
  }

  Future<void> _loadEscenario() async {
    final data = await escenarioService.getEscenarioById(2);
    setState(() => escenarioData = data);
  }

  void calcular() {
    final m = double.tryParse(_massController.text);
    final a = double.tryParse(_accelerationController.text);
    final f = double.tryParse(_forceController.text);

    double masa = m ?? 0;
    double aceleracion = a ?? 0;
    double fuerza = f ?? 0;

    setState(() {
      _position = 0;
      _velocity = 0;
      _maxDistance = 0;

      if (_selectedOption == "Fuerza") {
        if (masa > 0 && aceleracion > 0) {
          fuerza = masa * aceleracion;
          _result =
              "F = m × a = ${masa.toStringAsFixed(2)} × ${aceleracion.toStringAsFixed(2)} = ${fuerza.toStringAsFixed(2)} N";
          _velocity = aceleracion;
          _maxDistance = fuerza * 5;
        } else {
          _result = "Ingresa masa y aceleración válidas.";
        }
      } else if (_selectedOption == "Masa") {
        if (fuerza > 0 && aceleracion != 0) {
          masa = fuerza / aceleracion;
          _result =
              "m = F / a = ${fuerza.toStringAsFixed(2)} / ${aceleracion.toStringAsFixed(2)} = ${masa.toStringAsFixed(2)} kg";
          _velocity = aceleracion;
          _maxDistance = fuerza * 5;
        } else {
          _result = "Ingresa fuerza y aceleración válidas.";
        }
      } else if (_selectedOption == "Aceleración") {
        if (fuerza > 0 && masa != 0) {
          aceleracion = fuerza / masa;
          _result =
              "a = F / m = ${fuerza.toStringAsFixed(2)} / ${masa.toStringAsFixed(2)} = ${aceleracion.toStringAsFixed(2)} m/s²";
          _velocity = aceleracion;
          _maxDistance = fuerza * 5;
        } else {
          _result = "Ingresa fuerza y masa válidas.";
        }
      }

      simulationStarted = true; // ✅ Marca como iniciada
      startSimulation();
    });
  }

  void startSimulation() {
    _timer?.cancel();
    _position = 0;

    if (_velocity <= 0) return;

    double speed = (_velocity * 3).clamp(0.8, 15);
    double limit = _maxDistance.clamp(100, 400);

    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      setState(() {
        _position += speed;
        if (_position >= limit) {
          _position = limit;
          timer.cancel();
        }
      });
    });
  }

  // ✅ NUEVA FUNCIÓN: Actualizar progreso manualmente
  Future<void> _actualizarProgreso() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final userId = auth.userId!;
      await apiService.actualizarProgreso(userId, 2, 33.32); // 🔹 Escenario 2

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Escenario completado. Progreso actualizado."),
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
    _massController.dispose();
    _accelerationController.dispose();
    _forceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(currentRoute: "/escenario2"),
      body:
          escenarioData == null
              ? const Center(child: CircularProgressIndicator())
              : LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          escenarioData!.nombre,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          escenarioData!.descripcion,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 20),
                        _buildSimulacionUI(),
                        const SizedBox(height: 20),
                        _buildResultadoUI(),
                        const SizedBox(height: 20),
                        // ✅ Botón Finalizar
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
                      ],
                    ),
                  );
                },
              ),
    );
  }

  Widget _buildSimulacionUI() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: _buildSimulacionVisual()),
        const SizedBox(width: 20),
        Expanded(flex: 1, child: _buildControlsUI()),
      ],
    );
  }

  Widget _buildSimulacionVisual() {
    return Container(
      margin: const EdgeInsets.all(8),
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black26),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.center,
            child: Container(
              height: 60,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.brown.shade300,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  20,
                  (i) => Container(
                    width: 4,
                    height: 60,
                    color: Colors.brown.shade700,
                  ),
                ),
              ),
            ),
          ),
          AnimatedPositioned(
            duration: const Duration(milliseconds: 30),
            left: _position.clamp(0, 400),
            bottom: 30,
            child: Container(
              width: 60,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    offset: Offset(2, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: const Center(
                child: Text("🚂", style: TextStyle(fontSize: 26)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsUI() {
    return Column(
      children: [
        DropdownButton<String>(
          value: _selectedOption,
          items: const [
            DropdownMenuItem(value: "Fuerza", child: Text("Calcular Fuerza")),
            DropdownMenuItem(value: "Masa", child: Text("Calcular Masa")),
            DropdownMenuItem(
              value: "Aceleración",
              child: Text("Calcular Aceleración"),
            ),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _selectedOption = value;
              _result = "Aquí aparecerá el resultado.";
            });
          },
        ),
        const SizedBox(height: 20),
        if (_selectedOption == "Fuerza" || _selectedOption == "Aceleración")
          TextField(
            controller: _massController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Masa (kg)",
              border: OutlineInputBorder(),
            ),
          ),
        const SizedBox(height: 20),
        if (_selectedOption == "Fuerza" || _selectedOption == "Masa")
          TextField(
            controller: _accelerationController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Aceleración (m/s²)",
              border: OutlineInputBorder(),
            ),
          ),
        const SizedBox(height: 20),
        if (_selectedOption == "Masa" || _selectedOption == "Aceleración")
          TextField(
            controller: _forceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Fuerza (N)",
              border: OutlineInputBorder(),
            ),
          ),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: calcular, child: const Text("Calcular")),
      ],
    );
  }

  Widget _buildResultadoUI() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.blueAccent),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        "$_result\n\n📘 Según la segunda ley de Newton, la fuerza neta es el producto de la masa del objeto por su aceleración (F = m × a).",
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}
