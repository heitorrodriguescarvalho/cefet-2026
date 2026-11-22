import 'package:flutter/foundation.dart';
import 'package:resolve_ai/src/data/repositories/account_repository.dart';
import 'package:resolve_ai/src/models/account.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({required this.repository});

  final AccountRepository repository;

  Account? _currentAccount;
  bool _isLoading = false;
  bool _isInitializing = true;
  String? _error;

  Account? get currentAccount => _currentAccount;
  bool get isAuthenticated => _currentAccount != null;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;
  String? get error => _error;

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  Future<void> loadSession() async {
    _isInitializing = true;
    _error = null;
    notifyListeners();

    try {
      _currentAccount = await repository.getCurrentSession();
    } catch (e) {
      _error = 'Não foi possível restaurar a sessão: $e';
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String emailOrRegistration,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final account = await repository.findByCredentials(
        emailOrRegistration: emailOrRegistration,
        password: password,
      );
      if (account == null) {
        _error = 'E-mail/matrícula ou senha inválidos.';
        return false;
      }
      await repository.saveSession(account.id);
      _currentAccount = account;
      return true;
    } catch (e) {
      _error = 'Não foi possível entrar na conta: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAccount({
    required String name,
    required String emailOrRegistration,
    required String password,
    required UserRole role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final exists = await repository.existsByEmailOrRegistration(
        emailOrRegistration,
      );
      if (exists) {
        _error = 'Já existe uma conta cadastrada com este e-mail ou matrícula.';
        return false;
      }

      final account = Account(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim(),
        emailOrRegistration: emailOrRegistration.trim(),
        password: password,
        role: role,
      );
      await repository.saveAccount(account);
      await repository.saveSession(account.id);
      _currentAccount = account;
      return true;
    } catch (e) {
      _error = 'Não foi possível criar o perfil: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String emailOrRegistration,
    required UserRole role,
  }) async {
    final current = _currentAccount;
    if (current == null) {
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final exists = await repository.existsByEmailOrRegistration(
        emailOrRegistration,
        excludingAccountId: current.id,
      );
      if (exists) {
        _error = 'Este e-mail ou matrícula já está em uso por outra conta.';
        return false;
      }

      final updated = current.copyWith(
        name: name.trim(),
        emailOrRegistration: emailOrRegistration.trim(),
        role: role,
      );
      await repository.saveAccount(updated);
      _currentAccount = updated;
      return true;
    } catch (e) {
      _error = 'Não foi possível atualizar o perfil: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await repository.clearSession();
      _currentAccount = null;
    } catch (e) {
      _error = 'Não foi possível encerrar a sessão: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
