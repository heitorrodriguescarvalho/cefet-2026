import 'package:flutter/foundation.dart';
import 'package:resolve_ai/src/data/repositories/ticket_repository.dart';
import 'package:resolve_ai/src/models/ticket.dart';

enum TicketFilter {
  all('Todos'),
  critical('Críticos'),
  open('Abertos'),
  inProgress('Em andamento');

  const TicketFilter(this.label);

  final String label;
}

class TicketListViewModel extends ChangeNotifier {
  TicketListViewModel({required this.repository});

  final TicketRepository repository;

  List<Ticket> _tickets = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  TicketFilter _selectedFilter = TicketFilter.all;

  List<Ticket> get tickets => List.unmodifiable(_tickets);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  TicketFilter get selectedFilter => _selectedFilter;

  bool get hasAnyTickets => _tickets.isNotEmpty;

  bool get hasActiveFilters =>
      _selectedFilter != TicketFilter.all || _searchQuery.trim().isNotEmpty;

  List<Ticket> get filteredTickets {
    final query = _searchQuery.trim().toLowerCase();
    return _tickets.where((ticket) {
      final matchesFilter = switch (_selectedFilter) {
        TicketFilter.all => true,
        TicketFilter.critical => ticket.priority == TicketPriority.critical,
        TicketFilter.open => ticket.status == TicketStatus.open,
        TicketFilter.inProgress => ticket.status == TicketStatus.inProgress,
      };
      final matchesQuery =
          query.isEmpty ||
          '${ticket.title} ${ticket.location} ${ticket.id}'
              .toLowerCase()
              .contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  bool get isEmpty => filteredTickets.isEmpty;

  String get countLabel {
    final count = filteredTickets.length;
    return '$count ${count == 1 ? 'chamado' : 'chamados'}';
  }

  Future<void> loadTickets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tickets = await repository.getAllTickets();
    } catch (e) {
      _error = 'Não foi possível carregar os chamados: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(TicketFilter filter) {
    if (_selectedFilter == filter) return;
    _selectedFilter = filter;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedFilter = TicketFilter.all;
    notifyListeners();
  }
}
