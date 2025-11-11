import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../config/api.dart';

class GestionarUsuariosPage extends StatefulWidget {
  const GestionarUsuariosPage({super.key});

  @override
  State<GestionarUsuariosPage> createState() => _GestionarUsuariosPageState();
}

class _GestionarUsuariosPageState extends State<GestionarUsuariosPage> {
  List<dynamic> usuarios = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    cargarUsuarios();
  }

  Future<void> cargarUsuarios() async {
    setState(() => loading = true);
    try {
      final res = await http.get(
        Uri.parse('${ApiConfig.baseUrl}:3000/api/usuarios'),
      );
      if (res.statusCode == 200) {
        setState(() => usuarios = jsonDecode(res.body));
      }
    } catch (e) {
      debugPrint("⚠️ Error al obtener usuarios: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> eliminarUsuario(int id) async {
    final res = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}:3000/api/usuarios/$id'),
    );
    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Usuario eliminado correctamente")),
      );
      cargarUsuarios();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al eliminar el usuario")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
          onRefresh: cargarUsuarios,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: usuarios.length,
            itemBuilder: (context, i) {
              final user = usuarios[i];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: Text(user['nombre'][0].toUpperCase()),
                  ),
                  title: Text(user['nombre']),
                  subtitle: Text("${user['email']} • Rol: ${user['rol']}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => eliminarUsuario(user['id']),
                  ),
                ),
              );
            },
          ),
        );
  }
}
