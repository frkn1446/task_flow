import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(await bootstrapApp(showOnboarding: true));
}
