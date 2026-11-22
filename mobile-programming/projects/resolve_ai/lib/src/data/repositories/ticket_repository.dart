import 'package:hive/hive.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/data/services/local_storage_service.dart';
import 'package:resolve_ai/src/models/ticket.dart';

class TicketRepository {
  TicketRepository();

  Box get _ticketsBox => Hive.box(LocalStorageService.tableTickets);
  Box get _categoriesBox => Hive.box(LocalStorageService.tableCategories);

  Future<List<String>> getCategories() async {
    try {
      final categories = <String>[...AppConstants.defaultCategories];
      final seen = categories.map((item) => item.toLowerCase()).toSet();

      for (final raw in _categoriesBox.values) {
        String? name;
        if (raw is Map) {
          final map = Map<String, dynamic>.from(raw);
          name = map['name']?.toString().trim();
        } else if (raw is String) {
          name = raw.trim();
        }
        if (name != null &&
            name.isNotEmpty &&
            seen.add(name.toLowerCase())) {
          categories.add(name);
        }
      }
      return categories;
    } catch (e) {
      throw Exception('Failed to load categories: $e');
    }
  }

  Future<bool> categoryExists(String name) async {
    try {
      final normalized = name.trim().toLowerCase();
      final categories = await getCategories();
      return categories.any((item) => item.toLowerCase() == normalized);
    } catch (e) {
      throw Exception('Failed to check category existence: $e');
    }
  }

  Future<String> addCategory(String name) async {
    try {
      final trimmed = name.trim();
      final key = trimmed.toLowerCase();
      await _categoriesBox.put(key, {'name': trimmed});
      return trimmed;
    } catch (e) {
      throw Exception('Failed to save category: $e');
    }
  }

  Future<List<Ticket>> getAllTickets() async {
    try {
      final tickets = _ticketsBox.values
          .whereType<Map>()
          .map((raw) => Ticket.fromMap(Map<String, dynamic>.from(raw)))
          .toList();
      tickets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tickets;
    } catch (e) {
      throw Exception('Failed to load tickets: $e');
    }
  }

  Future<Ticket?> getTicketById(String id) async {
    try {
      final raw = _ticketsBox.get(id);
      if (raw is! Map) {
        return null;
      }
      return Ticket.fromMap(Map<String, dynamic>.from(raw));
    } catch (e) {
      throw Exception('Failed to load ticket details: $e');
    }
  }

  Future<Ticket> createTicket({
    required String title,
    required String category,
    required String location,
    required TicketPriority priority,
    required String description,
    required String requesterName,
    List<String> photoPaths = const [],
  }) async {
    try {
      final nextCode = _generateNextTicketCode();
      final ticket = Ticket(
        id: nextCode,
        title: title.trim(),
        category: category.trim(),
        location: location.trim(),
        priority: priority,
        status: TicketStatus.open,
        description: description.trim(),
        requesterName: requesterName.trim(),
        assigneeName: AppConstants.unassignedLabel,
        createdAt: DateTime.now(),
        photoPaths: List<String>.from(photoPaths),
      );
      await _ticketsBox.put(ticket.id, ticket.toMap());
      return ticket;
    } catch (e) {
      throw Exception('Failed to create ticket: $e');
    }
  }

  Future<Ticket> updateTicket(Ticket ticket) async {
    try {
      await _ticketsBox.put(ticket.id, ticket.toMap());
      return ticket;
    } catch (e) {
      throw Exception('Failed to update ticket: $e');
    }
  }

  String _generateNextTicketCode() {
    var maxNumber = AppConstants.initialTicketNumber - 1;
    for (final key in _ticketsBox.keys) {
      final keyText = key.toString();
      if (keyText.startsWith(AppConstants.ticketCodePrefix)) {
        final numberPart = keyText.substring(
          AppConstants.ticketCodePrefix.length,
        );
        final parsed = int.tryParse(numberPart);
        if (parsed != null && parsed > maxNumber) {
          maxNumber = parsed;
        }
      }
    }
    return '${AppConstants.ticketCodePrefix}${maxNumber + 1}';
  }
}
