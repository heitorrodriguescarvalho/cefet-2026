import 'package:hive/hive.dart';
import 'package:netflix/src/data/services/local_storage_service.dart';
import 'package:netflix/src/models/access_account.dart';

class AccessAccountRepository {
  final LocalStorageService db = LocalStorageService.instance;

  Future<void> createUser(AccessAccount account) async {
    final box = Hive.box(LocalStorageService.accessAcountTable);

    await box.put(account.email, account.password);
  }

  Future<AccessAccount?> getUser(String email, String password) async {
    final box = Hive.box(LocalStorageService.accessAcountTable);
    final dbPassword = box.get(email);

    if (dbPassword != null && password == dbPassword) {
      return AccessAccount(email: email, password: password);
    } else {
      return null;
    }
  }

  Future<bool> checkEmailExists(String email) async {
    final box = Hive.box(LocalStorageService.accessAcountTable);

    return box.containsKey(email);
  }
}
