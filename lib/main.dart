import 'package:flutter/material.dart';
import 'app.dart';
import 'injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create();
  runApp(services.wrap(const MiniShopApp()));
}
