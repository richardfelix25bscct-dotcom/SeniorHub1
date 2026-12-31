import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/senior_hub_controller.dart';
import 'services/local_storage_service.dart';
import 'services/senior_hub_database.dart';
import 'services/supabase_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  // Use SQLite on native mobile/desktop platforms; gracefully fall back to
  // SharedPreferences when running in Web browsers.
  final database = kIsWeb ? null : await SeniorHubDatabase.open();
  // Initializes Supabase Auth ONLY when public SUPABASE_URL + SUPABASE_ANON_KEY
  // are supplied via --dart-define (never bundles service_role secrets).
  final authService = await SupabaseAuthService.initializeIfConfigured();
  final controller = SeniorHubController(
    storage: storage,
    database: database,
    authService: authService,
  );
  await controller.initialize();
  runApp(SeniorHubApp(controller: controller));
}
