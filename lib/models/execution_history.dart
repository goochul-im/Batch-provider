import 'package:hive/hive.dart';

part 'execution_history.g.dart';

@HiveType(typeId: 2)
class ExecutionHistory extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String itemId;

  @HiveField(2)
  String itemName;

  @HiveField(3)
  DateTime executedAt;

  @HiveField(4)
  bool success;

  @HiveField(5)
  String? output;

  @HiveField(6)
  String? errorMessage;

  @HiveField(7)
  int? exitCode;

  ExecutionHistory({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.executedAt,
    required this.success,
    this.output,
    this.errorMessage,
    this.exitCode,
  });
}
