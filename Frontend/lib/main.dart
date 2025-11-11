import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'src/services/authContext.dart';
import 'src/pages/home.dart';
import 'src/pages/inercia.dart';
import 'src/pages/fuerza.dart';
import 'src/pages/login.dart';
import 'src/pages/register.dart';
import 'src/admin/admin_dashboard.dart';
import 'src/pages/menuEscenarios.dart';
import 'src/pages/movimientoCircular.dart';
import 'src/pages/progreso_resultados.dart';
import 'src/pages/poleas.dart';
import 'src/pages/accionReaccion.dart';
import 'src/pages/planoInclinado.dart';
import 'src/pages/cuestionario.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const NewtonPlayApp(),
    ),
  );
}

class NewtonPlayApp extends StatelessWidget {
  const NewtonPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NewtonPlay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.blueAccent,
        scaffoldBackgroundColor: Colors.white,
        textTheme: GoogleFonts.poppinsTextTheme(Theme.of(context).textTheme),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.blue.shade50,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blueAccent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.blueAccent, width: 2),
          ),
          labelStyle: const TextStyle(color: Colors.black87),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),

      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomePage(),
        '/register': (context) => const RegisterPage(),
        '/login': (context) => const LoginPage(),
        '/menuEscenarios': (context) => const MenuEscenariosPage(),
        '/adminDashboard': (context) => const AdminDashboard(),
        '/progreso_resultados': (context) => const ProgresoResultadosPage(),

        '/escenario1': (context) => const InerciaPage(),
        '/escenario2': (context) => const FuerzaPage(),
        '/escenario3': (context) => const MovimientoCircular(),
        '/escenario4': (context) => const EscenarioPoleas(),
        '/escenario5': (context) => const AccionReaccionPage(),
        '/escenario6': (context) {
          final auth = Provider.of<AuthProvider>(context, listen: false);
          return CuestionarioScreen(usuarioId: auth.userId!, escenarioId: 6);
        },
        '/escenario7': (context) => const PlanoInclinadoPage(),
        // Agregar más escenarios si es necesario
      },
      onGenerateRoute: (settings) {
        final auth = Provider.of<AuthProvider>(
          navigatorKey.currentContext!,
          listen: false,
        );

        if ((settings.name?.startsWith("/escenario") ?? false) &&
            !auth.isLoggedIn) {
          return MaterialPageRoute(builder: (_) => const LoginPage());
        }

        return null;
      },
      navigatorKey: navigatorKey,
    );
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
