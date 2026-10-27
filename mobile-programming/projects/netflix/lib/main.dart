import 'package:flutter/material.dart';
import 'package:netflix/src/core/app.dart';
import 'package:netflix/src/data/services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  LocalStorageService.instance.initDB();

  runApp(const App());
}
