import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'core/config/providers.dart';
import 'services/cache_service.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Caricamento .env con fallback
  Map<String, String> env = {};
  try {
    await dotenv.load(fileName: ".env");
    env = dotenv.env;
  } catch (e) {
    debugPrint("Info: .env file not found, using defaults and dart-define");
  }

  // Inizializzazione configurazione
  AppConfig.init(env);

  // 🔹 SharedPreferences (ok sync iniziale)
  final prefs = await SharedPreferences.getInstance();

  // 🔹 Istanza Supabase (NON init qui)
  final supabase = SupabaseService();

  // 🔥 IMPORTANTISSIMO: UI parte subito
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        supabaseServiceProvider.overrideWithValue(supabase),
      ],
      child: const WayraApp(),
    ),
  );

  // 🔹 inizializzazioni pesanti dopo avvio UI
  _initBackground(supabase);
}

Future<void> _initBackground(SupabaseService supabase) async {
  try {
    await CacheService.init();
  } catch (e) {
    debugPrint("Cache init error: $e");
  }

  try {
    await supabase.init();
  } catch (e) {
    debugPrint("Supabase init error: $e");
  }
}
