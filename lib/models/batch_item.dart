import 'package:hive/hive.dart';

part 'batch_item.g.dart';

enum ItemType {
  batchFile,
  command,
}

@HiveType(typeId: 0)
class BatchItem extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String path; // File path for batch files, command string for commands

  @HiveField(4)
  int itemTypeIndex; // 0 = batchFile, 1 = command

  @HiveField(5)
  int iconCodePoint;

  @HiveField(6)
  String iconFontFamily;

  @HiveField(7)
  String? categoryId;

  @HiveField(8)
  bool isFavorite;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  DateTime? lastRunAt;

  @HiveField(11)
  int runCount;

  @HiveField(12)
  int? iconColor;

  BatchItem({
    required this.id,
    required this.name,
    this.description,
    required this.path,
    required this.itemTypeIndex,
    this.iconCodePoint = 0xe047, // terminal icon
    this.iconFontFamily = 'MaterialIcons',
    this.categoryId,
    this.isFavorite = false,
    required this.createdAt,
    this.lastRunAt,
    this.runCount = 0,
    this.iconColor,
  });

  ItemType get itemType => ItemType.values[itemTypeIndex];
  set itemType(ItemType type) => itemTypeIndex = type.index;

  BatchItem copyWith({
    String? id,
    String? name,
    String? description,
    String? path,
    int? itemTypeIndex,
    int? iconCodePoint,
    String? iconFontFamily,
    String? categoryId,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? lastRunAt,
    int? runCount,
    int? iconColor,
  }) {
    return BatchItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      path: path ?? this.path,
      itemTypeIndex: itemTypeIndex ?? this.itemTypeIndex,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      iconFontFamily: iconFontFamily ?? this.iconFontFamily,
      categoryId: categoryId ?? this.categoryId,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      lastRunAt: lastRunAt ?? this.lastRunAt,
      runCount: runCount ?? this.runCount,
      iconColor: iconColor ?? this.iconColor,
    );
  }
}
