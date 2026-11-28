import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_shell.dart';
import 'state/app_state.dart';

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
        listenable: appState,
        builder: (_, __) => appState.loggedIn ? const HomeShell() : const LoginScreen(),
      ),
    );
  }
}