import 'package:flutter/material.dart';
import 'package:resolve_ai/src/core/app.dart';
import 'package:resolve_ai/src/data/services/local_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageService.instance.initDB();
  runApp(const App());
}
