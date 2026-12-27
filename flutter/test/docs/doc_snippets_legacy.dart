// The guide's example for an app still on the old library.
// ignore_for_file: deprecated_member_use
// [START legacy_bridge]
import 'package:flutter/material.dart';
import 'package:m3e_ui_kit/legacy_material.dart';
import 'package:m3e_ui_kit/m3e_ui_kit.dart';

class MyLegacyApp extends StatelessWidget {
  const MyLegacyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(colorSchemeSeed: const Color(0xFF6750A4)),
      builder: (context, child) => M3ELegacyMaterialBridge(child: child!),
      home: const Scaffold(
        appBar: M3ESecondaryAppBar(title: 'Budgets'),
        body: Text('Hello'),
      ),
    );
  }
}
// [END legacy_bridge]
