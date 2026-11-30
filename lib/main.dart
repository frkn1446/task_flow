import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/app.dart';
import 'package:task_flow/app/locale.dart';
import 'package:task_flow/core/theme/fonts.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeAppLocale();
  registerFontLicenses();
  runApp(const ProviderScope(child: TaskFlowApp()));
}
