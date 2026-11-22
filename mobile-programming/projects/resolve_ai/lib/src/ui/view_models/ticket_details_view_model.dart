import 'package:flutter/foundation.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/data/repositories/account_repository.dart';
import 'package:resolve_ai/src/data/repositories/ticket_repository.dart';
import 'package:resolve_ai/src/models/account.dart';
import 'package:resolve_ai/src/models/ticket.dart';

class TicketDetailsViewModel extends ChangeNotifier {
  TicketDetailsViewModel({
    required this.ticketRepository,
    required this.accountRepository,
  });

  final TicketRepository ticketRepository;
  final AccountRepository accountRepository;

  Ticket? _ticket;
  List<Account> _technicians = [];
  bool _isLoading = false;
  String? _error;
  bool _hasChanges = false;

  Ticket? get ticket => _ticket;
  List<Account> get technicians => List.unmodifiable(_technicians);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _ticket == null;
  bool get hasChanges => _hasChanges;

  Future<void> loadTicket(String ticketId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _ticket = await ticketRepository.getTicketById(ticketId);
      _technicians = await accountRepository.getTechnicians();
    } catch (e) {
      _error = 'Não foi possível carregar os detalhes do chamado: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> assignTechnician(String technicianName) async {
    final current = _ticket;
    if (current == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updated = current.copyWith(assigneeName: technicianName);
      _ticket = await ticketRepository.updateTicket(updated);
      _hasChanges = true;
      return true;
    } catch (e) {
      _error = 'Não foi possível atribuir o técnico: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateStatus(TicketStatus status) async {
    final current = _ticket;
    if (current == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updated = current.copyWith(status: status);
      _ticket = await ticketRepository.updateTicket(updated);
      _hasChanges = true;
      return true;
    } catch (e) {
      _error = 'Não foi possível atualizar o status: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> startService(String currentUserName) async {
    final current = _ticket;
    if (current == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final assignee = current.assigneeName == AppConstants.unassignedLabel
          ? currentUserName
          : current.assigneeName;
      final updated = current.copyWith(
        status: TicketStatus.inProgress,
        assigneeName: assignee,
      );
      _ticket = await ticketRepository.updateTicket(updated);
      _hasChanges = true;
      return true;
    } catch (e) {
      _error = 'Não foi possível iniciar o atendimento: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> completeTicket() => updateStatus(TicketStatus.done);

  Future<bool> reopenTicket() => updateStatus(TicketStatus.inProgress);
}
