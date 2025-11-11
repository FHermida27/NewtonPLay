import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/logroService.dart';
import '../services/authContext.dart';
import '../navBar/navbar.dart';

class ProgresoResultadosPage extends StatefulWidget {
  const ProgresoResultadosPage({super.key});

  @override
  State<ProgresoResultadosPage> createState() => _ProgresoResultadosPageState();
}

class _ProgresoResultadosPageState extends State<ProgresoResultadosPage>
    with SingleTickerProviderStateMixin {
  bool _logrosVerificados = false;

  late TabController _tabController;
  final ApiService api = ApiService();
  final LogroService logroService = LogroService();

  late Future<List<dynamic>> _progresos;
  late Future<List<dynamic>> _resultados;
  late Future<List<dynamic>> _logros;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _tabController = TabController(length: 2, vsync: this);
    _progresos = api.getProgresosUsuario(auth.userId!);
    _resultados = api.getResultadosUsuario(auth.userId!);
    _logros = logroService.getLogrosUsuario(auth.userId!);
  }

  Future<void> _verificarYCrearLogros(int userId, double porcentaje) async {
    final logros = await logroService.getLogrosUsuario(userId);
    List<String> nombres =
        logros.map((l) => l['nombre_logro'] as String).toList();

    if (porcentaje >= 16.6 && !nombres.contains("¡Primer paso!")) {
      await logroService.crearLogro(
        userId,
        "¡Primer paso!",
        "Completaste tu primer escenario.",
      );
    }

    if (porcentaje >= 50 && !nombres.contains("A mitad de camino")) {
      await logroService.crearLogro(
        userId,
        "A mitad de camino",
        "Has completado el 50% de los escenarios.",
      );
    }

    if (porcentaje >= 100 && !nombres.contains("Maestro de la física")) {
      await logroService.crearLogro(
        userId,
        "Maestro de la física",
        "Has completado todos los escenarios. ¡Eres una leyenda!",
      );
    }

    setState(() {
      _logros = logroService.getLogrosUsuario(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: const NavBar(currentRoute: "/progreso_resultados"),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Text(
            "Progreso y Resultados de ${auth.userName}",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
          const SizedBox(height: 10),
          TabBar(
            controller: _tabController,
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.grey,
            tabs: const [Tab(text: "Progreso"), Tab(text: "Resultados")],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildProgresoTab(auth.userId!),
                _buildResultadosTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgresoTab(int userId) {
    return FutureBuilder<List<dynamic>>(
      future: _progresos,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        final data = snapshot.data!;
        if (data.isEmpty) {
          return const Center(
            child: Text("Aún no tienes progreso registrado."),
          );
        }

        final progreso = data.first;
        final dynamic valor = progreso['porcentaje_avance'];
        final double porcentaje =
            valor is num
                ? valor.toDouble()
                : double.tryParse(valor.toString()) ?? 0.0;

        // 🔹 Verificar logros solo una vez
        if (!_logrosVerificados) {
          _logrosVerificados = true;
          _verificarYCrearLogros(userId, porcentaje);
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.timeline, color: Colors.blue, size: 50),
                      const SizedBox(height: 10),
                      Text(
                        "Escenarios completados: ${progreso['escenarios_completados']}",
                      ),
                      Text("Avance total: ${porcentaje.toStringAsFixed(2)}%"),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "🏆 Logros desbloqueados",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              FutureBuilder<List<dynamic>>(
                future: _logros,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final logros = snapshot.data ?? [];
                  if (logros.isEmpty) {
                    return const Text("Aún no has desbloqueado logros.");
                  }
                  return Column(
                    children:
                        logros
                            .map(
                              (l) => ListTile(
                                leading: const Icon(
                                  Icons.emoji_events,
                                  color: Colors.amber,
                                ),
                                title: Text(l['nombre_logro']),
                                subtitle: Text(l['descripcion'] ?? ''),
                              ),
                            )
                            .toList(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResultadosTab() {
    return FutureBuilder<List<dynamic>>(
      future: _resultados,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }
        final data = snapshot.data!;
        if (data.isEmpty) {
          return const Center(
            child: Text("Aún no tienes resultados registrados."),
          );
        }
        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, i) {
            final r = data[i];
            return ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: Text("Puntaje: ${r['puntaje']}"),
              subtitle: Text(
                "Fecha: ${r['fecha']}\nIntentos: ${r['intentos'] ?? 'N/A'}",
              ),
              isThreeLine: true,
            );
          },
        );
      },
    );
  }
}
