import 'package:flutter/foundation.dart';
import 'package:resolve_ai/src/core/constants.dart';
import 'package:resolve_ai/src/data/repositories/ticket_repository.dart';
import 'package:resolve_ai/src/models/ticket.dart';

class NewTicketViewModel extends ChangeNotifier {
  NewTicketViewModel({required this.repository});

  final TicketRepository repository;

  List<String> _categories = List<String>.from(AppConstants.defaultCategories);
  String? _selectedCategory;
  TicketPriority? _selectedPriority;
  final List<String> _photoPaths = [];
  bool _isLoading = false;
  String? _error;

  List<String> get categories => List.unmodifiable(_categories);
  String? get selectedCategory => _selectedCategory;
  TicketPriority? get selectedPriority => _selectedPriority;
  List<String> get photoPaths => List.unmodifiable(_photoPaths);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCategories() async {
    _error = null;
    try {
      _categories = await repository.getCategories();
    } catch (e) {
      _error = 'Não foi possível carregar as categorias: $e';
    } finally {
      notifyListeners();
    }
  }

  Future<String?> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return 'Digite um nome para a categoria.';
    }

    _error = null;
    try {
      final exists = await repository.categoryExists(trimmed);
      if (exists) {
        return 'Esta categoria já existe.';
      }

      final created = await repository.addCategory(trimmed);
      _categories = await repository.getCategories();
      _selectedCategory = created;
      notifyListeners();
      return null;
    } catch (e) {
      _error = 'Não foi possível salvar a categoria: $e';
      notifyListeners();
      return 'Não foi possível salvar a categoria.';
    }
  }

  void selectCategory(String category) {
    _selectedCategory = category;
    _error = null;
    notifyListeners();
  }

  void selectPriority(TicketPriority priority) {
    _selectedPriority = priority;
    _error = null;
    notifyListeners();
  }

  void addPhotoPath(String path) {
    if (path.isEmpty) return;
    _photoPaths.add(path);
    notifyListeners();
  }

  void removePhotoAt(int index) {
    if (index < 0 || index >= _photoPaths.length) return;
    _photoPaths.removeAt(index);
    notifyListeners();
  }

  void resetForm() {
    _selectedCategory = null;
    _selectedPriority = null;
    _photoPaths.clear();
    _error = null;
    notifyListeners();
  }

  Future<Ticket?> submitTicket({
    required String title,
    required String location,
    required String description,
    required String requesterName,
  }) async {
    final category = _selectedCategory;
    final priority = _selectedPriority;
    if (category == null || priority == null) {
      return null;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final created = await repository.createTicket(
        title: title,
        category: category,
        location: location,
        priority: priority,
        description: description,
        requesterName: requesterName,
        photoPaths: _photoPaths,
      );
      _selectedCategory = null;
      _selectedPriority = null;
      _photoPaths.clear();
      return created;
    } catch (e) {
      _error = 'Não foi possível abrir o chamado: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
