import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/supabase_config.dart';
import 'services/auth_service.dart';
import 'services/items_service.dart';

// Values from --dart-define-from-file=env.json win, so anyone can point the app
// at another project. Otherwise use the project built into supabase_config.dart.
const _urlOverride = String.fromEnvironment('SUPABASE_URL');
const _keyOverride = String.fromEnvironment('SUPABASE_ANON_KEY');
const supabaseUrl = _urlOverride == '' ? supabaseProjectUrl : _urlOverride;
const supabaseAnonKey = _keyOverride == '' ? supabasePublishableKey : _keyOverride;

/// False when no Supabase URL/key is set, so the app runs on fake data.
bool supabaseEnabled = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (isMissingConfig(supabaseUrl) || isMissingConfig(supabaseAnonKey)) {
    debugPrint('Supabase URL/key missing: fill in lib/core/supabase_config.dart. '
        'Running on fake data.');
  } else {
    // publishableKey is the new name for the anon key. Either key works.
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
    supabaseEnabled = true;
    authService.useSupabase();
    itemsService.useSupabase();
  }

  runApp(const PasaApp());
}
