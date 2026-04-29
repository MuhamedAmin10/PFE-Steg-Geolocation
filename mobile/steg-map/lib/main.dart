import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/login_screen.dart';
import 'screens/technician_home_screen.dart';
import 'services/api_client.dart';
import 'state/auth_controller.dart';

void main() {
  runApp(const StegTechApp());
}

class StegTechApp extends StatelessWidget {
  const StegTechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AuthController>(
      create: (_) => AuthController(ApiClient())..initialize(),
      child: MaterialApp(
        title: 'STEG Technician',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0057B8)),
          useMaterial3: true,
        ),
        home: const RootGate(),
      ),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (context, auth, _) {
        if (!auth.initialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (auth.isAuthenticated) {
          return const TechnicianHomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
