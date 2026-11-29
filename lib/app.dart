import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_shell.dart';
import 'services/auth_service.dart';

class PasaApp extends StatelessWidget {
  const PasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pasa',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      darkTheme: buildAppThemeDark(),
      home: ListenableBuilder(
        listenable: authService,
        builder: (_, __) => authService.loggedIn ? const HomeShell() : const LoginScreen(),
      ),
    );
  }
}