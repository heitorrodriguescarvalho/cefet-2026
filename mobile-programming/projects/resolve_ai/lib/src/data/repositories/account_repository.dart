import 'package:hive/hive.dart';
import 'package:resolve_ai/src/data/services/local_storage_service.dart';
import 'package:resolve_ai/src/models/account.dart';

class AccountRepository {
  AccountRepository();

  static const String _sessionAccountIdKey = 'current_account_id';

  Box get _accountsBox => Hive.box(LocalStorageService.tableAccounts);
  Box get _sessionBox => Hive.box(LocalStorageService.tableSession);

  Future<List<Account>> getAllAccounts() async {
    try {
      return _accountsBox.values
          .whereType<Map>()
          .map((raw) => Account.fromMap(Map<String, dynamic>.from(raw)))
          .toList();
    } catch (e) {
      throw Exception('Failed to load accounts: $e');
    }
  }

  Future<Account?> getCurrentSession() async {
    try {
      final accountId = _sessionBox.get(_sessionAccountIdKey) as String?;
      if (accountId == null || accountId.isEmpty) {
        return null;
      }
      final raw = _accountsBox.get(accountId);
      if (raw is! Map) {
        return null;
      }
      return Account.fromMap(Map<String, dynamic>.from(raw));
    } catch (e) {
      throw Exception('Failed to load current session: $e');
    }
  }

  Future<Account?> findByCredentials({
    required String emailOrRegistration,
    required String password,
  }) async {
    try {
      final normalizedLogin = emailOrRegistration.trim().toLowerCase();
      final accounts = await getAllAccounts();
      for (final account in accounts) {
        if (account.emailOrRegistration.trim().toLowerCase() ==
                normalizedLogin &&
            account.password == password) {
          return account;
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to validate credentials: $e');
    }
  }

  Future<bool> existsByEmailOrRegistration(
    String emailOrRegistration, {
    String? excludingAccountId,
  }) async {
    try {
      final normalizedLogin = emailOrRegistration.trim().toLowerCase();
      final accounts = await getAllAccounts();
      return accounts.any(
        (account) =>
            account.id != excludingAccountId &&
            account.emailOrRegistration.trim().toLowerCase() == normalizedLogin,
      );
    } catch (e) {
      throw Exception('Failed to check account existence: $e');
    }
  }

  Future<Account> saveAccount(Account account) async {
    try {
      await _accountsBox.put(account.id, account.toMap());
      return account;
    } catch (e) {
      throw Exception('Failed to save account: $e');
    }
  }

  Future<void> saveSession(String accountId) async {
    try {
      await _sessionBox.put(_sessionAccountIdKey, accountId);
    } catch (e) {
      throw Exception('Failed to save session: $e');
    }
  }

  Future<void> clearSession() async {
    try {
      await _sessionBox.delete(_sessionAccountIdKey);
    } catch (e) {
      throw Exception('Failed to clear session: $e');
    }
  }

  Future<List<Account>> getTechnicians() async {
    try {
      final accounts = await getAllAccounts();
      final technicians =
          accounts.where((account) => account.isTechnician).toList()..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
      return technicians;
    } catch (e) {
      throw Exception('Failed to load technicians: $e');
    }
  }
}
