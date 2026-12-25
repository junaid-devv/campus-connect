import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/data/latest.dart' as timezone;

import 'app.dart';
import 'core/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!AppConfig.isConfigured) {
    runApp(const SetupApp());
    return;
  }
  timezone.initializeTimeZones();
  try {
    await Supabase.initialize(
      url: AppConfig.url,
      publishableKey: AppConfig.publishableKey,
    );
    runApp(CampusApp(client: Supabase.instance.client));
  } catch (_) {
    runApp(const SetupApp(initializationFailed: true));
  }
}
