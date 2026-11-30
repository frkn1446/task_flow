import 'package:material_ui/material_ui.dart';

/// Root widget: MaterialApp, theme and localization wiring (DESIGN §1.1).
///
/// The router (ROADMAP 0.3.8) and theme engine (0.3.9) replace the
/// placeholder home later.
class TaskFlowApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(),
    );
  }
}
