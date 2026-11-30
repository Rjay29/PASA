import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'services/auth_service.dart';
import 'services/items_service.dart';

/// Supabase config comes from --dart-define-from-file=env.json (see env.example.json).
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// False when env.json was not given, so the app runs on fake data.
bool supabaseEnabled = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
    debugPrint('Supabase config not provided (no --dart-define-from-file=env.json). '
        'Skipping Supabase init and running on fake data.');
  } else {
    // publishableKey is the new name for the anon key. Either key works.
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
    supabaseEnabled = true;
    authService.useSupabase();
    itemsService.useSupabase();
  }

  runApp(const PasaApp());
}
