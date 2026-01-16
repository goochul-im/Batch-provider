// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'execution_history.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ExecutionHistoryAdapter extends TypeAdapter<ExecutionHistory> {
  @override
  final int typeId = 2;

  @override
  ExecutionHistory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExecutionHistory(
      id: fields[0] as String,
      itemId: fields[1] as String,
      itemName: fields[2] as String,
      executedAt: fields[3] as DateTime,
      success: fields[4] as bool,
      output: fields[5] as String?,
      errorMessage: fields[6] as String?,
      exitCode: fields[7] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, ExecutionHistory obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.itemId)
      ..writeByte(2)
      ..write(obj.itemName)
      ..writeByte(3)
      ..write(obj.executedAt)
      ..writeByte(4)
      ..write(obj.success)
      ..writeByte(5)
      ..write(obj.output)
      ..writeByte(6)
      ..write(obj.errorMessage)
      ..writeByte(7)
      ..write(obj.exitCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExecutionHistoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
