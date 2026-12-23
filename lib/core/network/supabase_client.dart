import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Central Supabase bootstrap. Uses only publishable client configuration;
/// privileged keys never belong in Flutter.
class SupabaseBootstrap {
  SupabaseBootstrap._();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    final url = dotenv.env['SUPABASE_URL'];
    final key = dotenv.env['SUPABASE_PUBLISHABLE_KEY'];
    if (url == null || url.isEmpty || key == null || key.isEmpty) {
      throw StateError(
        'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY must be set in .env.local',
      );
    }
    await Supabase.initialize(url: url, publishableKey: key);
    _initialized = true;
  }

  static SupabaseClient get client => Supabase.instance.client;
}
