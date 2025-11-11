import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CuestionarioScreen extends StatefulWidget {
  final int usuarioId;
  final int escenarioId;

  const CuestionarioScreen({
    super.key,
    required this.usuarioId,
    required this.escenarioId,
  });

  @override
  State<CuestionarioScreen> createState() => _CuestionarioScreenState();
}

class _CuestionarioScreenState extends State<CuestionarioScreen> {
  final ApiService apiService = ApiService();

  int _nivelActual = 1;
  int _preguntaActual = 0;
  int _puntaje = 0;
  bool _bloquearBotones = false;
  bool _cargando = true;
  bool _respuestaSeleccionada = false;

  List<dynamic> _preguntas = [];
  List<String> _opcionesActuales = [];

  @override
  void initState() {
    super.initState();
    _cargarPreguntas();
  }

  Future<void> _cargarPreguntas() async {
    setState(() {
      _cargando = true;
      _preguntaActual = 0;
      _puntaje = 0;
    });

    try {
      final preguntas = await apiService.getPreguntasPorDificultad(
        widget.escenarioId,
        _nivelActual,
      );

      if (preguntas.isNotEmpty) {
        setState(() {
          _preguntas = preguntas;
          _generarOpcionesAleatorias();
          _cargando = false;
        });
      } else {
        _mostrarDialogo(
          'No hay preguntas disponibles para el nivel $_nivelActual.',
        );
      }
    } catch (e) {
      _mostrarDialogo('Error al cargar preguntas: $e');
    }
  }

  void _generarOpcionesAleatorias() {
    if (_preguntas.isEmpty) return;

    final pregunta = _preguntas[_preguntaActual];
    final opciones = List<String>.from(pregunta['opciones']);
    final correcta = pregunta['respuesta_correcta'] as String;

    opciones.remove(correcta);
    opciones.shuffle();
    final incorrectas = opciones.take(2).toList();

    final listaFinal = <String>[...incorrectas, correcta]..shuffle();

    setState(() {
      _opcionesActuales = List<String>.from(listaFinal);
      _respuestaSeleccionada = false;
      _bloquearBotones = false;
    });
  }

  Future<void> _verificarRespuesta(String seleccion) async {
    if (_bloquearBotones) return;

    setState(() {
      _bloquearBotones = true;
      _respuestaSeleccionada = true;
    });

    final pregunta = _preguntas[_preguntaActual];
    final correcta = pregunta['respuesta_correcta'];
    final esCorrecta = seleccion == correcta;

    if (esCorrecta) _puntaje++;

    try {
      await apiService.registrarIntento(
        usuarioId: widget.usuarioId,
        preguntaId: pregunta['id_pregunta'] ?? pregunta['id'],
        respuestaUsuario: seleccion,
        esCorrecta: esCorrecta,
      );
    } catch (e) {
      print("⚠️ Error registrando intento: $e");
    }

    setState(() {});
  }

  void _siguientePregunta() {
    if (_preguntaActual < _preguntas.length - 1) {
      setState(() => _preguntaActual++);
      _generarOpcionesAleatorias();
    } else {
      _finalizarNivel();
    }
  }

  Future<void> _finalizarNivel() async {
    final totalPreguntas = _preguntas.length;
    final porcentaje = (_puntaje / totalPreguntas) * 100;
    final completado = porcentaje == 100;

    try {
      await apiService.guardarResultado(
        widget.usuarioId,
        widget.escenarioId,
        _puntaje,
      );
      if (_nivelActual == 3 && completado) {
        await _actualizarProgresoFinal();
      }
    } catch (e) {
      print("Error guardando resultado: $e");
    }

    if (completado && _nivelActual < 3) {
      final siguienteNivel = _nivelActual + 1;
      final siguientes = await apiService.getPreguntasPorDificultad(
        widget.escenarioId,
        siguienteNivel,
      );

      if (siguientes.isEmpty) {
        _mostrarDialogo('¡Has completado el último nivel disponible!');
        return;
      }

      setState(() {
        _nivelActual = siguienteNivel;
        _preguntas = siguientes;
        _preguntaActual = 0;
        _puntaje = 0;
      });

      _generarOpcionesAleatorias();
      _mostrarDialogo('¡Felicidades! Ahora estás en el nivel $_nivelActual.');
    } else {
      _mostrarDialogo(
        completado
            ? '¡Excelente! Completaste todos los niveles.'
            : 'Nivel finalizado. Tu puntaje fue $_puntaje de $totalPreguntas.',
      );
    }
  }

  Future<void> _actualizarProgresoFinal() async {
    try {
      final progreso = await apiService.getProgresoPorUsuario(widget.usuarioId);

      int completados =
          int.tryParse(progreso['escenarios_completados'].toString()) ?? 0;
      double porcentaje =
          double.tryParse(progreso['porcentaje_avance'].toString()) ?? 0.0;

      // 📘 Ajusta este número según el ID del escenario (por ejemplo, 3)
      if (completados < widget.escenarioId) {
        completados = widget.escenarioId;
        porcentaje = (completados / 7) * 100; // suponiendo 7 escenarios totales

        await apiService.actualizarProgreso(
          widget.usuarioId,
          completados,
          porcentaje,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✅ Progreso actualizado correctamente."),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      print("⚠️ Error al actualizar progreso: $e");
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

  void _mostrarDialogo(String mensaje, {bool continuar = false}) {
    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => AlertDialog(
              backgroundColor: Colors.deepPurple[900],
              title: const Text(
                'Resultado',
                style: TextStyle(color: Colors.yellowAccent),
              ),
              content: Text(
                mensaje,
                style: const TextStyle(color: Colors.white),
              ),
              actions: [
                if (continuar)
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _cargarPreguntas();
                    },
                    child: const Text(
                      'Continuar',
                      style: TextStyle(color: Colors.greenAccent),
                    ),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Aceptar',
                    style: TextStyle(color: Colors.orangeAccent),
                  ),
                ),
              ],
            ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    final pregunta = _preguntas[_preguntaActual];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("¿Quién quiere ser Newtonario?"),
        backgroundColor: Colors.deepPurple[800],
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNivelIndicator(),
              _buildPreguntaCard(pregunta),
              _buildOpciones(),
              if (_respuestaSeleccionada)
                ElevatedButton(
                  onPressed: _siguientePregunta,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text("Siguiente pregunta"),
                ),
              _buildProgreso(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNivelIndicator() {
    return Text(
      'Nivel de dificultad: $_nivelActual',
      style: const TextStyle(
        color: Colors.yellowAccent,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildPreguntaCard(dynamic pregunta) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.deepPurple[700],
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(color: Colors.amber, blurRadius: 10, spreadRadius: 1),
        ],
      ),
      child: Text(
        pregunta['enunciado'] ?? 'Sin texto',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildOpciones() {
    final pregunta = _preguntas[_preguntaActual];
    final correcta = pregunta['respuesta_correcta'];

    return Column(
      children:
          _opcionesActuales.map((opcion) {
            final esCorrecta = opcion == correcta;
            final colorBoton =
                !_respuestaSeleccionada
                    ? Colors.deepPurple[600]
                    : esCorrecta
                    ? Colors.green
                    : Colors.redAccent;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorBoton,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 24,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _verificarRespuesta(opcion),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    opcion,
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildProgreso() {
    return Column(
      children: [
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: (_preguntaActual + 1) / _preguntas.length,
          color: Colors.amberAccent,
          backgroundColor: Colors.deepPurple[900],
          minHeight: 8,
        ),
        const SizedBox(height: 10),
        Text(
          'Pregunta ${_preguntaActual + 1} de ${_preguntas.length}',
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
