import 'package:hive_flutter/hive_flutter.dart';
import '../models/batch_item.dart';
import '../models/category.dart';
import '../models/execution_history.dart';

class StorageService {
  static const String batchItemsBox = 'batch_items';
  static const String categoriesBox = 'categories';
  static const String historyBox = 'execution_history';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(BatchItemAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(ExecutionHistoryAdapter());

    // Open boxes
    await Hive.openBox<BatchItem>(batchItemsBox);
    await Hive.openBox<Category>(categoriesBox);
    await Hive.openBox<ExecutionHistory>(historyBox);
    await Hive.openBox(settingsBox);
  }

  // Batch Items
  static Box<BatchItem> get batchItems => Hive.box<BatchItem>(batchItemsBox);

  static Future<void> saveBatchItem(BatchItem item) async {
    await batchItems.put(item.id, item);
  }

  static Future<void> deleteBatchItem(String id) async {
    await batchItems.delete(id);
  }

  static List<BatchItem> getAllBatchItems() {
    return batchItems.values.toList();
  }

  static BatchItem? getBatchItem(String id) {
    return batchItems.get(id);
  }

  // Categories
  static Box<Category> get categories => Hive.box<Category>(categoriesBox);

  static Future<void> saveCategory(Category category) async {
    await categories.put(category.id, category);
  }

  static Future<void> deleteCategory(String id) async {
    await categories.delete(id);
  }

  static List<Category> getAllCategories() {
    return categories.values.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  // Execution History
  static Box<ExecutionHistory> get history => Hive.box<ExecutionHistory>(historyBox);

  static Future<void> saveHistory(ExecutionHistory entry) async {
    await history.put(entry.id, entry);

    // Keep only last 100 entries
    if (history.length > 100) {
      final entries = history.values.toList()
        ..sort((a, b) => b.executedAt.compareTo(a.executedAt));

      for (int i = 100; i < entries.length; i++) {
        await history.delete(entries[i].id);
      }
    }
  }

  static List<ExecutionHistory> getRecentHistory({int limit = 20}) {
    final entries = history.values.toList()
      ..sort((a, b) => b.executedAt.compareTo(a.executedAt));
    return entries.take(limit).toList();
  }

  // Settings
  static Box get settings => Hive.box(settingsBox);

  static T? getSetting<T>(String key, {T? defaultValue}) {
    return settings.get(key, defaultValue: defaultValue) as T?;
  }

  static Future<void> setSetting<T>(String key, T value) async {
    await settings.put(key, value);
  }
}
