import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/batch_item.dart';
import '../models/category.dart' as models;
import '../models/execution_history.dart';
import '../services/storage_service.dart';
import '../services/command_service.dart';

class BatchProvider extends ChangeNotifier {
  static const _uuid = Uuid();

  List<BatchItem> _items = [];
  List<models.Category> _categories = [];
  List<ExecutionHistory> _history = [];

  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _showOnlyFavorites = false;

  // Getters
  List<BatchItem> get items => _filteredItems;
  List<models.Category> get categories => _categories;
  List<ExecutionHistory> get history => _history;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  bool get showOnlyFavorites => _showOnlyFavorites;

  List<BatchItem> get _filteredItems {
    var filtered = _items.toList();

    // Filter by category
    if (_selectedCategoryId != null) {
      filtered = filtered.where((item) => item.categoryId == _selectedCategoryId).toList();
    }

    // Filter by favorites
    if (_showOnlyFavorites) {
      filtered = filtered.where((item) => item.isFavorite).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((item) =>
        item.name.toLowerCase().contains(query) ||
        (item.description?.toLowerCase().contains(query) ?? false) ||
        item.path.toLowerCase().contains(query)
      ).toList();
    }

    // Sort: favorites first, then by name
    filtered.sort((a, b) {
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return filtered;
  }

  List<BatchItem> get favoriteItems => _items.where((item) => item.isFavorite).toList();

  List<BatchItem> get recentItems {
    final sorted = _items.where((item) => item.lastRunAt != null).toList()
      ..sort((a, b) => b.lastRunAt!.compareTo(a.lastRunAt!));
    return sorted.take(10).toList();
  }

  // Initialize
  Future<void> init() async {
    _items = StorageService.getAllBatchItems();
    _categories = StorageService.getAllCategories();
    _history = StorageService.getRecentHistory();
    notifyListeners();
  }

  // Batch Item CRUD
  Future<BatchItem> addBatchItem({
    required String name,
    required String path,
    required ItemType type,
    String? description,
    String? categoryId,
    int iconCodePoint = 0xe047,
    String iconFontFamily = 'MaterialIcons',
    int? iconColor,
  }) async {
    final item = BatchItem(
      id: _uuid.v4(),
      name: name,
      path: path,
      itemTypeIndex: type.index,
      description: description,
      categoryId: categoryId,
      iconCodePoint: iconCodePoint,
      iconFontFamily: iconFontFamily,
      iconColor: iconColor,
      createdAt: DateTime.now(),
    );

    await StorageService.saveBatchItem(item);
    _items.add(item);
    notifyListeners();

    return item;
  }

  Future<void> updateBatchItem(BatchItem item) async {
    await StorageService.saveBatchItem(item);
    final index = _items.indexWhere((i) => i.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
    notifyListeners();
  }

  Future<void> deleteBatchItem(String id) async {
    await StorageService.deleteBatchItem(id);
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> toggleFavorite(BatchItem item) async {
    item.isFavorite = !item.isFavorite;
    await updateBatchItem(item);
  }

  // Category CRUD
  Future<models.Category> addCategory({
    required String name,
    int iconCodePoint = 0xe2c7,
    String iconFontFamily = 'MaterialIcons',
    int? color,
  }) async {
    final category = models.Category(
      id: _uuid.v4(),
      name: name,
      iconCodePoint: iconCodePoint,
      iconFontFamily: iconFontFamily,
      color: color,
      sortOrder: _categories.length,
      createdAt: DateTime.now(),
    );

    await StorageService.saveCategory(category);
    _categories.add(category);
    notifyListeners();

    return category;
  }

  Future<void> updateCategory(models.Category category) async {
    await StorageService.saveCategory(category);
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
    }
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    // Remove category reference from items
    for (final item in _items.where((i) => i.categoryId == id)) {
      item.categoryId = null;
      await StorageService.saveBatchItem(item);
    }

    await StorageService.deleteCategory(id);
    _categories.removeWhere((c) => c.id == id);

    if (_selectedCategoryId == id) {
      _selectedCategoryId = null;
    }

    notifyListeners();
  }

  // Filtering
  void setSelectedCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setShowOnlyFavorites(bool value) {
    _showOnlyFavorites = value;
    notifyListeners();
  }

  // Execution
  Future<CommandResult> executeItem(BatchItem item) async {
    final result = await CommandService.execute(item);
    _history = StorageService.getRecentHistory();
    notifyListeners();
    return result;
  }

  Future<CommandResult> executeItemInTerminal(BatchItem item) async {
    final result = await CommandService.executeInTerminal(item);
    _history = StorageService.getRecentHistory();
    notifyListeners();
    return result;
  }

  // Import batch file
  Future<BatchItem?> importBatchFile(String filePath) async {
    final isValid = await CommandService.validateBatchFile(filePath);
    if (!isValid) return null;

    final name = CommandService.extractFileName(filePath) ?? 'Untitled';

    return addBatchItem(
      name: name,
      path: filePath,
      type: ItemType.batchFile,
    );
  }

  // Get category by ID
  models.Category? getCategoryById(String? id) {
    if (id == null) return null;
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get items by category
  List<BatchItem> getItemsByCategory(String? categoryId) {
    if (categoryId == null) {
      return _items.where((item) => item.categoryId == null).toList();
    }
    return _items.where((item) => item.categoryId == categoryId).toList();
  }

  // Get item count by category
  int getItemCount(String? categoryId) {
    return getItemsByCategory(categoryId).length;
  }
}
