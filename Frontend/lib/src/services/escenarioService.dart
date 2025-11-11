// lib/src/services/escenarioService.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/escenario.dart';
import '../models/simulacion.dart';
import '../config/api.dart';

class EscenarioService {
  final String baseApi = "${ApiConfig.baseUrl}:3000/api";

  Future<Escenario?> getEscenarioById(int id) async {
    try {
      final res = await http.get(Uri.parse('$baseApi/escenarios/$id'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return Escenario.fromJson(Map<String, dynamic>.from(data));
      } else {
        print(
          'EscenarioService.getEscenarioById error: ${res.statusCode} ${res.body}',
        );
        return null;
      }
    } catch (e) {
      print('EscenarioService.getEscenarioById exception: $e');
      return null;
    }
  }

  Future<void> registrarSimulacion(
    Escenario escenario,
    Map<String, dynamic> datos, {
    int? userId, // 👈 agregamos opcional el id del usuario
  }) async {
    try {
      final sim = Simulacion(
        idEscenario: escenario.idEscenario,
        fuerza:
            (datos['fuerza'] is num)
                ? (datos['fuerza'] as num).toDouble()
                : (datos['fuerza'] == null
                    ? null
                    : double.tryParse(datos['fuerza'].toString())),
        masa:
            (datos['masa'] is num)
                ? (datos['masa'] as num).toDouble()
                : (datos['masa'] == null
                    ? null
                    : double.tryParse(datos['masa'].toString())),
        aceleracion:
            (datos['aceleracion'] is num)
                ? (datos['aceleracion'] as num).toDouble()
                : (datos['aceleracion'] == null
                    ? null
                    : double.tryParse(datos['aceleracion'].toString())),
        coefFriccion:
            (datos['coefFriccion'] is num)
                ? (datos['coefFriccion'] as num).toDouble()
                : (datos['coefFriccion'] == null
                    ? null
                    : double.tryParse(datos['coefFriccion'].toString())),
        resultado: datos['resultado']?.toString(),
        velocidad:
            (datos['velocidad'] is num)
                ? (datos['velocidad'] as num).toDouble()
                : (datos['velocidad'] == null
                    ? null
                    : double.tryParse(datos['velocidad'].toString())),
      );

      // Construimos el body manualmente
      final Map<String, dynamic> body = sim.toJson();

      if (userId != null) {
        body['id_usuario'] = userId;
      }
      print('📦 Body que se enviará a simulaciones: ${json.encode(body)}');
      body.removeWhere((key, value) => value == null);
      final res = await http.post(
        Uri.parse('$baseApi/simulaciones'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (res.statusCode == 200 || res.statusCode == 201) {
        print('✅ Simulación registrada correctamente');
      } else {
        print('❌ Error al registrar simulación: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      print('💥 Exception registrarSimulacion: $e');
    }
  }
}
