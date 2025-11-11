import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api.dart';
import 'dart:convert';

class GestionarEscenariosPage extends StatefulWidget {
  const GestionarEscenariosPage({super.key});

  @override
  State<GestionarEscenariosPage> createState() =>
      _GestionarEscenariosPageState();
}

class _GestionarEscenariosPageState extends State<GestionarEscenariosPage> {
  List<dynamic> escenarios = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargarEscenarios();
  }

  Future<void> cargarEscenarios() async {
    setState(() => loading = true);
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}:3000/api/escenarios'),
      );
      if (res.statusCode == 200) {
        setState(() => escenarios = jsonDecode(res.body));
      }
    } catch (e) {
      debugPrint("⚠️ Error al obtener escenarios: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> eliminarEscenario(int id) async {
    final res = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}:3000/api/escenarios/$id'),
    );
    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Escenario eliminado correctamente")),
      );
      cargarEscenarios();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al eliminar el escenario")),
      );
    }
  }

  Future<void> crearEscenario() async {
    final TextEditingController nombreCtrl = TextEditingController();
    final TextEditingController descripcionCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Nuevo Escenario"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: "Nombre"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descripcionCtrl,
                  decoration: const InputDecoration(labelText: "Descripción"),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancelar"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nombreCtrl.text.isEmpty || descripcionCtrl.text.isEmpty) {
                    return;
                  }
                  final res = await http.post(
                    Uri.parse('${ApiConfig.baseUrl}:3000/api/escenarios'),
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'nombre': nombreCtrl.text,
                      'descripcion': descripcionCtrl.text,
                    }),
                  );
                  if (res.statusCode == 201) {
                    Navigator.pop(context);
                    cargarEscenarios();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Escenario creado con éxito"),
                      ),
                    );
                  }
                },
                child: const Text("Guardar"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return loading
        ? const Center(child: CircularProgressIndicator())
        : Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: crearEscenario,
            backgroundColor: Colors.blueAccent,
            child: const Icon(Icons.add),
          ),
          body: RefreshIndicator(
            onRefresh: cargarEscenarios,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: escenarios.length,
              itemBuilder: (context, i) {
                final esc = escenarios[i];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(esc['nombre']),
                    subtitle: Text(esc['descripcion']),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => eliminarEscenario(esc['id']),
                    ),
                  ),
                );
              },
            ),
          ),
        );
  }
}
