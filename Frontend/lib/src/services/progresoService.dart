import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api.dart';

class ProgresoService {
  final String baseApi = "${ApiConfig.baseUrl}:3000/api";

  Future<void> actualizarProgreso(
    int idUsuario,
    int completados,
    double porcentaje,
  ) async {
    final res = await http.put(
      Uri.parse('$baseApi/progresos/actualizar'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'id_usuario': idUsuario,
        'escenarios_completados': completados,
        'porcentaje_avance': porcentaje,
      }),
    );

    if (res.statusCode == 200) {
      print('✅ Progreso actualizado correctamente');
    } else {
      print('⚠️ Error al actualizar progreso: ${res.statusCode} ${res.body}');
    }
  }
}
