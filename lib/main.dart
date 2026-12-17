import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/licenses/app_license_registry.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppLicenseRegistry.register();
  runApp(const ProviderScope(child: SunbeonDisplayApp()));
}
