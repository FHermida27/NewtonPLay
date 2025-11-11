import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/authContext.dart';
import '../navBar/navbar.dart';

class MenuEscenariosPage extends StatefulWidget {
  const MenuEscenariosPage({super.key});

  @override
  State<MenuEscenariosPage> createState() => _MenuEscenariosPageState();
}

class _MenuEscenariosPageState extends State<MenuEscenariosPage> {
  final ApiService apiService = ApiService();
  late Future<Map<String, dynamic>> _data;

  @override
  void initState() {
    super.initState();
    _data = _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data = _loadData(); // 🔁 vuelve a recargar progreso
  }

  Future<Map<String, dynamic>> _loadData() async {
    final escenarios = await apiService.getEscenarios();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final progreso = await apiService.getProgresoPorUsuario(auth.userId!);
    return {"escenarios": escenarios, "progreso": progreso};
  }

  void _irAEscenario(Map<String, dynamic> escenario) async {
    String ruta = '';
    final id = escenario['id_escenario'];

    switch (id) {
      case 1:
        ruta = '/escenario1';
        break;
      case 2:
        ruta = '/escenario2';
        break;
      case 3:
        ruta = '/escenario3';
        break;
      case 4:
        ruta = '/escenario4';
        break;
      case 5:
        ruta = '/escenario5';
        break;
      case 6:
        ruta = '/escenario6';
        break;
      case 7:
        ruta = '/escenario7';
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("🚧 Escenario aún no disponible")),
        );
        return;
    }

    final result = await Navigator.pushNamed(context, ruta);

    if (mounted && result == true) {
      setState(() {
        _data = _loadData();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    int crossAxisCount = screenWidth < 724 ? 3 : 4;

    return Scaffold(
      appBar: const NavBar(currentRoute: "/menuEscenarios"),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<Map<String, dynamic>>(
          future: _data,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            final escenarios = snapshot.data!["escenarios"];
            final progreso = snapshot.data!["progreso"];
            final completados = progreso["escenarios_completados"] ?? 0;

            return Column(
              children: [
                const Text(
                  "Menú de Escenarios",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "${double.tryParse(progreso['porcentaje_avance']?.toString() ?? '0')?.toStringAsFixed(2)}%",
                  style: TextStyle(
                    fontSize: 16,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: escenarios.length,
                    itemBuilder: (context, index) {
                      final escenario = escenarios[index];
                      final desbloqueado = index <= completados;
                      final imgPath = 'assets/esc${index + 1}.png';

                      return Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    imgPath,
                                    height: 100,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (_, __, ___) => const Icon(
                                          Icons.image_not_supported,
                                          size: 50,
                                          color: Colors.grey,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    escenario['nombre'] ?? "Sin nombre",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      escenario['descripcion'] ??
                                          "Sin descripción",
                                      textAlign: TextAlign.center,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton.icon(
                                    onPressed:
                                        desbloqueado
                                            ? () => _irAEscenario(escenario)
                                            : null,
                                    icon: Icon(
                                      desbloqueado
                                          ? Icons.play_arrow_rounded
                                          : Icons.lock_outline,
                                    ),
                                    label: Text(
                                      desbloqueado ? "Jugar" : "Bloqueado",
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                              ),
                            ),
                            if (desbloqueado)
                              const Positioned(
                                top: 8,
                                right: 8,
                                child: Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 24,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
