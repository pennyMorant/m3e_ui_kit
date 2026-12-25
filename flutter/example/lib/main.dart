import 'package:flutter/services.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';

export 'app.dart' show ExampleApp;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Draw behind the system bars, as the KMP sample's enableEdgeToEdge().
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  await M3EDynamicColor.load();
  runApp(const ExampleApp());
}
