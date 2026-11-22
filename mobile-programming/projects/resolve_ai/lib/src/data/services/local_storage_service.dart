import 'package:hive_flutter/hive_flutter.dart';

class LocalStorageService {
  LocalStorageService._init();

  static final LocalStorageService instance = LocalStorageService._init();

  static const String tableAccounts = 'tb_accounts';
  static const String tableSession = 'tb_session';
  static const String tableTickets = 'tb_tickets';
  static const String tableCategories = 'tb_categories';

  Future<void> initDB() async {
    await Hive.initFlutter();
    await Hive.openBox(tableAccounts);
    await Hive.openBox(tableSession);
    await Hive.openBox(tableTickets);
    await Hive.openBox(tableCategories);
  }
}
