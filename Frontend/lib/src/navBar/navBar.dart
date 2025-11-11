import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/authContext.dart';

class NavBar extends StatelessWidget implements PreferredSizeWidget {
  final String currentRoute;
  const NavBar({super.key, required this.currentRoute});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    // 🔹 Layout adaptable a tamaño de pantalla
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 850;

        return AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          automaticallyImplyLeading: false,
          title: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child:
                isMobile
                    ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset('assets/logo.jpg', height: 36),
                            const SizedBox(width: 10),
                            const Text(
                              "NewtonPlay",
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildNavContent(context, auth, isMobile),
                      ],
                    )
                    : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset('assets/logo.jpg', height: 40),
                            const SizedBox(width: 10),
                            const Text(
                              "NewtonPlay",
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        _buildNavContent(context, auth, isMobile),
                      ],
                    ),
          ),
        );
      },
    );
  }

  Widget _buildNavContent(
    BuildContext context,
    AuthProvider auth,
    bool isMobile,
  ) {
    if (!auth.isLoggedIn) {
      // 🔸 Si no está logueado
      return Wrap(
        spacing: 8,
        children: [
          _navTextButton(context, "/login", "Inicio de Sesión"),
          _navTextButton(context, "/register", "Registro"),
        ],
      );
    } else {
      // 🔸 Si está logueado
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            PopupMenuButton<String>(
              onSelected: (value) {
                Navigator.pushReplacementNamed(context, value);
              },
              itemBuilder:
                  (context) => const [
                    PopupMenuItem(
                      value: '/menuEscenarios',
                      child: Text("Menú de Escenarios"),
                    ),
                    PopupMenuItem(
                      value: '/escenario1',
                      child: Text("Escenario 1 - Inercia"),
                    ),
                    PopupMenuItem(
                      value: '/escenario2',
                      child: Text("Escenario 2 - Fuerza"),
                    ),
                    PopupMenuItem(
                      value: '/escenario3',
                      child: Text("Escenario 3 - Movimiento Circular"),
                    ),
                    PopupMenuItem(
                      value: '/escenario4',
                      child: Text("Escenario 4 - Poleas"),
                    ),
                    PopupMenuItem(
                      value: '/escenario5',
                      child: Text("Escenario 5 - Acción y Reacción"),
                    ),
                    PopupMenuItem(
                      value: '/escenario6',
                      child: Text("Escenario 6 - Millonario"),
                    ),
                    PopupMenuItem(
                      value: '/escenario7',
                      child: Text("Escenario 7 - Plano Inclinado"),
                    ),
                  ],
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.0),
                child: Text(
                  "Escenarios ▼",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            Text(
              "👋 ${auth.userName ?? 'Usuario'} (${auth.rol})",
              style: const TextStyle(fontSize: 14),
            ),
            TextButton(
              onPressed: () async {
                final result = await Navigator.pushNamed(
                  context,
                  '/progreso_resultados',
                );
                if (result == true && context.mounted) {
                  Navigator.pushReplacementNamed(
                    context,
                    '/progreso_resultados',
                  );
                }
              },
              child: const Text("Progreso y Resultados"),
            ),
            TextButton(
              onPressed: () {
                auth.logout();
                Navigator.pushReplacementNamed(context, '/home');
              },
              child: const Text("Salir"),
            ),
          ],
        ),
      );
    }
  }

  Widget _navTextButton(BuildContext context, String route, String label) {
    return TextButton(
      onPressed: () {
        Navigator.pushReplacementNamed(context, route);
      },
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(65);
}
