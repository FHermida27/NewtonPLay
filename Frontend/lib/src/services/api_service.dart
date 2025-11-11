import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api.dart';

class ApiService {
  final String baseUrl = "${ApiConfig.baseUrl}:3000/api";

  Future<List<dynamic>> getEscenarios() async {
    final response = await http.get(Uri.parse('$baseUrl/escenarios'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Error al obtener escenarios');
    }
  }

  Future<void> crearUsuario(
    String nombre,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/usuarios/register'), // 🔹 CORREGIDO AQUÍ
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'nombre': nombre,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al crear usuario: ${response.body}');
    }
  }

  Future<void> loginUsuario(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/usuarios/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al iniciar sesión: ${response.body}');
    }
  }

  // ================= PROGRESO ===================
  Future<void> guardarProgreso(
    int usuarioId,
    int escenarioId,
    double avance,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/progresos'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'usuarioId': usuarioId,
        'escenarioId': escenarioId,
        'avance': avance,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al guardar progreso: ${response.body}');
    }
  }

  Future<List<dynamic>> getProgresosUsuario(int usuarioId) async {
    final response = await http.get(Uri.parse('$baseUrl/progresos/$usuarioId'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data is Map<String, dynamic>) return [data];
      return List<Map<String, dynamic>>.from(data);
    } else {
      throw Exception('Error al obtener progreso del usuario');
    }
  }

  Future<void> actualizarProgreso(
    int idUsuario,
    int completados,
    double porcentaje,
  ) async {
    final res = await http.post(
      Uri.parse('$baseUrl/progresos'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'id_usuario': idUsuario,
        'escenarios_completados': completados,
        'porcentaje_avance': porcentaje,
      }),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      print('✅ Progreso actualizado correctamente');
    } else {
      print('⚠️ Error al actualizar progreso: ${res.statusCode} ${res.body}');
    }
  }

  Future<Map<String, dynamic>> getProgresoPorUsuario(int userId) async {
    final response = await http.get(Uri.parse('$baseUrl/progresos/$userId'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return {"escenarios_completados": 0, "porcentaje_avance": 0.0};
    }
  }

  // ================= RESULTADOS ===================
  Future<void> guardarResultado(
    int usuarioId,
    int escenarioId,
    int puntaje,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/resultados'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id_usuario': usuarioId,
        'id_escenario': escenarioId,
        'puntaje': puntaje,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Error al guardar resultado');
    }
  }

  Future<List<dynamic>> getResultadosUsuario(int usuarioId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/resultados/$usuarioId'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data);
    } else {
      throw Exception('Error al obtener resultados del usuario');
    }
  }

  // ================= PREGUNTAS ===================
  Future<List<dynamic>> getPreguntasPorDificultad(
    int escenarioId,
    int dificultadId,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl/preguntas/$escenarioId/$dificultadId'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data is List) {
        // 🔹 Convertimos las opciones (guardadas como JSON en MySQL) en listas reales
        return data.map((p) {
          final opciones =
              (p['opciones'] is String)
                  ? List<String>.from(json.decode(p['opciones']))
                  : List<String>.from(p['opciones'] ?? []);
          return {...p, 'opciones': opciones};
        }).toList();
      } else {
        return [];
      }
    } else {
      throw Exception('Error al obtener preguntas: ${response.body}');
    }
  }

  // ================= INTENTOS ===================
  Future<void> registrarIntento({
    required int usuarioId,
    required int preguntaId,
    required String respuestaUsuario,
    required bool esCorrecta,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/intentos'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'usuarioId': usuarioId,
        'preguntaId': preguntaId,
        'respuestaUsuario': respuestaUsuario,
        'esCorrecta': esCorrecta ? 1 : 0,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error al registrar intento: ${response.body}');
    }
  }

  Future<List<dynamic>> getIntentosUsuario(int usuarioId) async {
    final response = await http.get(Uri.parse('$baseUrl/intentos/$usuarioId'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Error al obtener intentos: ${response.body}');
    }
  }
}
