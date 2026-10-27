import 'package:hive_flutter/adapters.dart';

class LocalStorageService {
  static final LocalStorageService instance = LocalStorageService.init();

  static const String accessAcountTable = "tb_access_account";
  static const String profileTable = "tb_profile";

  LocalStorageService.init();

  Future<void> initDB() async {
    await Hive.initFlutter();
    await Hive.openBox(accessAcountTable);
    await Hive.openBox(profileTable);
  }
}
