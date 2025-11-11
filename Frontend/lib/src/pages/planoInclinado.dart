import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../navBar/navBar.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../services/authContext.dart';

// ======================
// 🧱 MODELOS POO
// ======================

class ObjetoFisico {
  double masa;
  double posicion; // 0 a 1 (proporción del plano): 0 = base (inicio), 1 = cima
  double velocidad; // m/s (positiva => hacia la cima)

  ObjetoFisico({required this.masa, this.posicion = 0.0, this.velocidad = 0.0});

  void mover(double aceleracion, double dt) {
    velocidad += aceleracion * dt;
    posicion += velocidad * dt;
    // límites
    if (posicion < 0) {
      posicion = 0;
      // si rebota le damos una pequeña inversión de velocidad para visualizar retorno
      if (velocidad < 0) velocidad = 0;
    }
    if (posicion > 1) {
      posicion = 1;
      if (velocidad > 0) velocidad = 0;
    }
  }

  void reiniciar({bool enBase = true}) {
    posicion = enBase ? 0.0 : 1.0;
    velocidad = 0.0;
  }
}

class PlanoInclinado {
  double angulo; // grados
  double friccion;
  double gravedad;

  PlanoInclinado({
    required this.angulo,
    required this.friccion,
    this.gravedad = 9.8,
  });

  /// Aceleración neta para intentar subir:
  /// a = F/m - (g sin θ + μ g cos θ)
  double calcularAceleracion(ObjetoFisico objeto, double fuerzaAplicada) {
    final double theta = angulo * pi / 180.0;
    final double gSin = gravedad * sin(theta);
    final double gCos = gravedad * cos(theta);
    final double resistencia = gSin + friccion * gCos;
    final double a = (fuerzaAplicada / objeto.masa) - resistencia;
    return a;
  }
}

class SimuladorPlanoInclinado {
  final PlanoInclinado plano;
  final ObjetoFisico objeto;
  double fuerzaAplicada;
  bool corriendo = false;
  Timer? _timer;

  Function()? onUpdate;
  Function(String)? onMensaje;

  SimuladorPlanoInclinado({
    required this.plano,
    required this.objeto,
    this.fuerzaAplicada = 0,
  });

  void iniciar() {
    if (corriendo) return;
    corriendo = true;
    const double dt = 0.02; // 20 ms por paso (suave)
    _timer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      final double a = plano.calcularAceleracion(objeto, fuerzaAplicada);
      // pequeña amortiguación en cada paso para estabilidad visual
      objeto.mover(a * 1.0, dt);

      // Condiciones: si ya alcanzó la cima
      if (objeto.posicion >= 1.0) {
        corriendo = false;
        _timer?.cancel();
        onMensaje?.call("🏁 El objeto alcanzó la cima. ¡Progreso completado!");
        // 🔹 Llamada para notificar el progreso completado
        Future.delayed(const Duration(milliseconds: 300), () {
          onMensaje?.call("🏁 Escenario finalizado. Actualizando progreso...");
        });
      } else {
        // si la aceleración es negativa y la velocidad llega a negativa, comenzará a retroceder
        // detectamos si se quedó sin impulso y empieza a retroceder hasta base
        if (a <= 0 && objeto.velocidad <= 0 && objeto.posicion <= 0.001) {
          corriendo = false;
          _timer?.cancel();
          onMensaje?.call(
            "❌ La fuerza no fue suficiente; no subió y regresó a la base.",
          );
        }
        // Si acel. negativa y la velocidad ya se invertió → se devuelve; parar al llegar a base
        if (objeto.posicion <= 0.0 && objeto.velocidad <= 0.0) {
          corriendo = false;
          _timer?.cancel();
          onMensaje?.call("El objeto volvió a la base.");
        }
      }

      onUpdate?.call();
    });
  }

  void detener() {
    corriendo = false;
    _timer?.cancel();
  }

  void reiniciar({bool enBase = true}) {
    detener();
    objeto.reiniciar(enBase: enBase);
  }
}

// ======================
// 🎨 INTERFAZ FLUTTER
// ======================

class PlanoInclinadoPage extends StatefulWidget {
  const PlanoInclinadoPage({super.key});

  @override
  State<PlanoInclinadoPage> createState() => _PlanoInclinadoPageState();
}

class _PlanoInclinadoPageState extends State<PlanoInclinadoPage> {
  late SimuladorPlanoInclinado simulador;
  String mensaje = "";
  final ApiService _apiService = ApiService();

  Future<void> _actualizarProgresoFinal() async {
    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final userId = auth.userId!;
      final progreso = await _apiService.getProgresoPorUsuario(userId);

      int completados =
          int.tryParse(progreso['escenarios_completados'].toString()) ?? 0;
      double porcentaje =
          double.tryParse(progreso['porcentaje_avance'].toString()) ?? 0.0;

      // Si no ha llegado al último escenario, lo actualizamos al 7 y 100%
      if (completados < 7) {
        completados = 7;
        porcentaje = 100.0;

        await _apiService.actualizarProgreso(userId, completados, porcentaje);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "🏆 Escenario final completado. ¡Progreso al 100%!",
              ),
              backgroundColor: Colors.green,
            ),
          );

          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      debugPrint("⚠️ Error al actualizar progreso: $e");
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

  @override
  void initState() {
    super.initState();
    final plano = PlanoInclinado(angulo: 30, friccion: 0.2);
    final objeto = ObjetoFisico(
      masa: 5,
      posicion: 0.0,
      velocidad: 0.0,
    ); // inicia en la base listo para subir
    simulador = SimuladorPlanoInclinado(plano: plano, objeto: objeto);
    simulador.onUpdate = () => setState(() {});
    simulador.onMensaje = (msg) => setState(() => mensaje = msg);
    simulador.onMensaje = (msg) {
      setState(() => mensaje = msg);

      if (msg.contains("🏁")) {
        // Si el mensaje indica que alcanzó la cima, actualizamos progreso
        _actualizarProgresoFinal();
      }
    };
  }

  @override
  void dispose() {
    simulador.detener();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(currentRoute: "/escenario7"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // fila principal: simulación y controles (responsive)
            LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide = constraints.maxWidth > 900;
                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: _buildSimulacionYResultados()),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: constraints.maxWidth * 0.35,
                        child: _buildControlesYFormulas(),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      _buildSimulacionYResultados(),
                      const SizedBox(height: 16),
                      _buildControlesYFormulas(),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 20),
            _buildExplicacion(),
          ],
        ),
      ),
    );
  }

  // ================== BLOQUES ==================

  Widget _buildSimulacionYResultados() {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [Colors.brown.shade200, Colors.brown.shade500],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: CustomPaint(
              painter: _PlanoPainter(
                angulo: simulador.plano.angulo,
                friccion: simulador.plano.friccion,
                posicion: simulador.objeto.posicion,
                fuerzaAplicada: simulador.fuerzaAplicada,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildResultados(),
      ],
    );
  }

  Widget _buildResultados() {
    final aceleracion = simulador.plano.calcularAceleracion(
      simulador.objeto,
      simulador.fuerzaAplicada,
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            "Fuerza aplicada: ${simulador.fuerzaAplicada.toStringAsFixed(2)} N",
          ),
          Text("Aceleración neta: ${aceleracion.toStringAsFixed(3)} m/s²"),
          Text(
            "Velocidad: ${simulador.objeto.velocidad.toStringAsFixed(3)} m/s",
          ),
          Text(
            "Posición: ${(simulador.objeto.posicion * 100).toStringAsFixed(1)} % del plano",
          ),
          const SizedBox(height: 6),
          Text(
            mensaje,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.indigo,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlesYFormulas() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(12),
        color: Colors.white.withOpacity(0.95),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Modo: Subir (la caja parte en la base)",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _slider("Ángulo (°)", simulador.plano.angulo, 1, 75, (v) {
            setState(() {
              simulador.plano.angulo = v;
              // reset visual message when changing geometry
              mensaje = "";
            });
          }),
          _slider("Masa (kg)", simulador.objeto.masa, 0.5, 50, (v) {
            setState(() {
              simulador.objeto.masa = v;
              mensaje = "";
            });
          }),
          _slider("Coef. fricción (μ)", simulador.plano.friccion, 0.0, 1.0, (
            v,
          ) {
            setState(() {
              simulador.plano.friccion = v;
              mensaje = "";
            });
          }),
          _slider("Fuerza aplicada (N)", simulador.fuerzaAplicada, 0, 400, (v) {
            setState(() {
              simulador.fuerzaAplicada = v;
              mensaje = "";
            });
          }),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {
                  // cada inicio parte desde la base
                  simulador.reiniciar(enBase: true);
                  mensaje = "";
                  simulador.iniciar();
                },
                child: const Text("Iniciar"),
              ),
              ElevatedButton(
                onPressed: () {
                  simulador.detener();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                child: const Text("Detener"),
              ),
              ElevatedButton(
                onPressed: () {
                  simulador.reiniciar(enBase: true);
                  setState(() {
                    mensaje = "";
                  });
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                child: const Text("Reiniciar"),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildFormulas(),
        ],
      ),
    );
  }

  Widget _buildFormulas() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.indigo),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Fórmulas usadas:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text("Resistencia total = m·g·sin(θ) + μ·m·g·cos(θ)"),
          Text("a = (F_aplicada / m) - (g·sin(θ) + μ·g·cos(θ))"),
          Text("v = v₀ + a·t"),
          Text("x = x₀ + v·t + ½·a·t²"),
        ],
      ),
    );
  }

  Widget _buildExplicacion() {
    return const Padding(
      padding: EdgeInsets.only(top: 8.0),
      child: Text(
        "La caja parte desde la base lista para subir. Si la fuerza aplicada es mayor "
        "que la suma de la componente de la gravedad y la fricción, la caja subirá. "
        "Si no, perderá velocidad y volverá a la base.",
        textAlign: TextAlign.justify,
      ),
    );
  }

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    final divisions = ((max - min) * 10).toInt().clamp(1, 1000);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("$label: ${value.toStringAsFixed(2)}"),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          label: value.toStringAsFixed(2),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// ======================
// 🎨 PAINTER — Textura y bloque
// ======================

class _PlanoPainter extends CustomPainter {
  final double angulo;
  final double friccion;
  final double posicion;
  final double fuerzaAplicada;

  _PlanoPainter({
    required this.angulo,
    required this.friccion,
    required this.posicion,
    required this.fuerzaAplicada,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double radians = angulo * pi / 180.0;
    // ancho útil del plano (dejamos márgenes laterales para estética)
    final double base = size.width * 0.88;
    // calculamos altura del triángulo del plano (puede ser > alto del canvas — lo limitamos)
    final double altura = base * tan(radians).abs();
    final double baseY = size.height * 0.86;
    final double leftMargin = (size.width - base) / 2.0;

    // 🔹 Fondo del plano (gradiente según fricción)
    final planoPaint =
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.brown.shade300.withOpacity(1 - friccion * 0.5),
              Colors.brown.shade700.withOpacity(0.9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(
            Rect.fromLTWH(leftMargin, baseY - altura, base, altura),
          );

    final bordePaint =
        Paint()
          ..color = Colors.black54
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;

    // Triángulo del plano: (left, baseY) -> (left+base, baseY) -> (left+base, baseY-altura)
    final path =
        Path()
          ..moveTo(leftMargin, baseY)
          ..lineTo(leftMargin + base, baseY)
          ..lineTo(leftMargin + base, baseY - altura)
          ..close();

    canvas.drawPath(path, planoPaint);
    canvas.drawPath(path, bordePaint);

    // 🟧 Dibujo de la "línea de rampa" que usaremos para ubicar la caja:
    final Paint linea =
        Paint()
          ..color = Colors.black26
          ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(leftMargin, baseY),
      Offset(leftMargin + base, baseY - altura),
      linea,
    );

    // 🔹 Posición del objeto: 'posicion' está en [0..1] donde 0 = base (leftMargin, baseY), 1 = cima (left+base, baseY-altura)
    final double recorrido = base * posicion;
    final double xOnSlope = leftMargin + recorrido;
    final double yOnSlope = baseY - recorrido * tan(radians);

    // Dibujo de la caja: rotada para alinearse con la pendiente
    final paintObjeto = Paint()..color = Colors.orangeAccent;
    canvas.save();
    canvas.translate(xOnSlope, yOnSlope);
    canvas.rotate(-radians);
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, -18), width: 40, height: 36),
      const Radius.circular(8),
    );
    canvas.drawRRect(rect, paintObjeto);

    // Etiqueta de fuerza sobre la caja (visual): un pequeño texto con la fuerza aplicada
    final textPainter = TextPainter(
      text: TextSpan(
        text: "${fuerzaAplicada.toStringAsFixed(0)} N",
        style: TextStyle(
          color: Colors.white.withOpacity(0.95),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout(minWidth: 0, maxWidth: 60);
    textPainter.paint(canvas, const Offset(-20, -36));
    canvas.restore();

    // 🔹 Sombra para realismo (debajo de la caja)
    final sombra =
        Paint()
          ..color = Colors.black.withOpacity(0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(xOnSlope, yOnSlope + 14), 10, sombra);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
