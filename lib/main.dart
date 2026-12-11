import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/supabase_config.dart';
import 'features/setup/setup_missing_app.dart';
import 'services/auth_service.dart';
import 'services/items_service.dart';
import 'services/chat_service.dart';

// Values from --dart-define-from-file=env.json win, so anyone can point the app
// at another project. Otherwise use the project built into supabase_config.dart.
const _urlOverride = String.fromEnvironment('SUPABASE_URL');
const _keyOverride = String.fromEnvironment('SUPABASE_ANON_KEY');
const supabaseUrl = _urlOverride == '' ? supabaseProjectUrl : _urlOverride;
const supabaseAnonKey = _keyOverride == '' ? supabasePublishableKey : _keyOverride;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (isMissingConfig(supabaseUrl) || isMissingConfig(supabaseAnonKey)) {
    debugPrint('Supabase URL/key missing: fill in lib/core/supabase_config.dart.');
    runApp(const SetupMissingApp());
    return;
  }

  // publishableKey is the new name for the anon key. Either key works.
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
  authService.start();
  itemsService.start();
  chatService.start();
  runApp(const PasaApp());
}
