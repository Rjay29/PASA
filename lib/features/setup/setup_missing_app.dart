import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Shown instead of the app when the Supabase URL or key is missing,
/// so nobody mistakes an unconnected app for a working one.
class SetupMissingApp extends StatelessWidget {
  const SetupMissingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pasa',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      darkTheme: buildAppThemeDark(),
      home: Builder(
        builder: (context) {
          final text = Theme.of(context).textTheme;
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.settings_outlined, size: 56),
                      const SizedBox(height: 16),
                      Text("App isn't set up", style: text.headlineSmall, textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      Text('Supabase URL/key missing.', style: text.bodyLarge, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      Text(
                        'Add them to lib/core/supabase_config.dart, or run with '
                        '--dart-define-from-file=env.json.',
                        style: text.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
