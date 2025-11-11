import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api.dart';

class LogroService {
  final String baseUrl = "${ApiConfig.baseUrl}:3000/api";

  Future<List<dynamic>> getLogrosUsuario(int userId) async {
    final response = await http.get(Uri.parse('$baseUrl/logros/$userId'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Error al obtener logros');
    }
  }

  Future<void> crearLogro(int userId, String nombre, String descripcion) async {
    final response = await http.post(
      Uri.parse('$baseUrl/logros'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'id_usuario': userId,
        'nombre_logro': nombre,
        'descripcion': descripcion,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al crear logro');
    }
  }
}
