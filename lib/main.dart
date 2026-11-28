import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

/// Supabase config comes from --dart-define-from-file=env.json (see env.example.json).
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// True when the app was started with Supabase config and initialized it.
bool supabaseEnabled = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    debugPrint('Supabase config not provided (no --dart-define-from-file=env.json). '
        'Skipping Supabase init and running on fake data.');
  } else {
    // publishableKey is the new name for the anon key; the legacy anon key works here too.
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
    supabaseEnabled = true;
  }

  runApp(const PasaApp());
}
