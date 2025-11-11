import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../navBar/navbar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService apiService = ApiService();
  late Future<List<dynamic>> escenariosFuture;

  @override
  void initState() {
    super.initState();
    escenariosFuture = apiService.getEscenarios();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const NavBar(currentRoute: "/home"),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ====== Sección Bienvenida ======
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 50),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade100, Colors.blue.shade100],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Texto
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Bienvenido a NewtonPlay",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple.shade700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Sumérgete en el emocionante mundo de la física a través de juegos interactivos y desafíos creativos. Aprende las leyes del movimiento de Newton como nunca antes.",
                          style: TextStyle(fontSize: 16, color: Colors.black87),
                        ),
                        const SizedBox(height: 25),
                      ],
                    ),
                  ),
                  const SizedBox(width: 30),
                  // Imagen
                  Expanded(
                    flex: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        'assets/fisica.png',
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 50),

            // ====== Sección Leyes del Movimiento ======
            const Text(
              "Descubre las Leyes del Movimiento",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildCard(
                    icon: Icons.circle_outlined,
                    title: "Ley de la Inercia",
                    description:
                        "Un objeto en reposo permanece en reposo y un objeto en movimiento permanece en movimiento con la misma velocidad y en la misma dirección, a menos que sea afectado por una fuerza desequilibrada.",
                    color: Colors.orangeAccent,
                  ),
                  _buildCard(
                    icon: Icons.flash_on_outlined,
                    title: "Ley Fundamental de la Dinámica",
                    description:
                        "La aceleración de un objeto es directamente proporcional a la fuerza neta que actúa sobre él e inversamente proporcional a su masa (F = ma).",
                    color: Colors.pinkAccent,
                  ),
                  _buildCard(
                    icon: Icons.sync_alt_rounded,
                    title: "Ley de Acción y Reacción",
                    description:
                        "Para cada acción, siempre hay una reacción opuesta e igual. Las fuerzas siempre vienen en pares.",
                    color: Colors.redAccent,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 60),

            // ====== Sección Final (Call to Action) ======
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 50),
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade300, Colors.blue.shade300],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    "¡Prepárate para la aventura!",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "No esperes más para dominar la física. Regístrate y comienza a explorar los desafíos de NewtonPlay hoy mismo.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.purple.shade700,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed:
                            () => Navigator.pushReplacementNamed(
                              context,
                              '/register',
                            ),
                        child: const Text("Crea tu Cuenta"),
                      ),
                      const SizedBox(width: 15),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
