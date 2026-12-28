import 'package:flutter/material.dart';
import 'package:flutter_verifyspeed/flutter_verifyspeed.dart';
import 'package:flutter_verifyspeed_example/backend/backend.dart';
import 'package:flutter_verifyspeed_example/home/home_page.dart';
import 'package:flutter_verifyspeed_example/settings/keys.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'VerifySpeed example',
    theme: ThemeData(colorSchemeSeed: Colors.green),
    home: HomePage(
      keys: Keys.fromEnvironment,
      verifySpeed: VerifySpeed.instance,
      createBackend: (serverKey) => Backend(serverKey: serverKey),
    ),
  );
}
