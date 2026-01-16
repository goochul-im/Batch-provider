// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'batch_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BatchItemAdapter extends TypeAdapter<BatchItem> {
  @override
  final int typeId = 0;

  @override
  BatchItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BatchItem(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String?,
      path: fields[3] as String,
      itemTypeIndex: fields[4] as int,
      iconCodePoint: fields[5] as int,
      iconFontFamily: fields[6] as String,
      categoryId: fields[7] as String?,
      isFavorite: fields[8] as bool,
      createdAt: fields[9] as DateTime,
      lastRunAt: fields[10] as DateTime?,
      runCount: fields[11] as int,
      iconColor: fields[12] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, BatchItem obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.path)
      ..writeByte(4)
      ..write(obj.itemTypeIndex)
      ..writeByte(5)
      ..write(obj.iconCodePoint)
      ..writeByte(6)
      ..write(obj.iconFontFamily)
      ..writeByte(7)
      ..write(obj.categoryId)
      ..writeByte(8)
      ..write(obj.isFavorite)
      ..writeByte(9)
      ..write(obj.createdAt)
      ..writeByte(10)
      ..write(obj.lastRunAt)
      ..writeByte(11)
      ..write(obj.runCount)
      ..writeByte(12)
      ..write(obj.iconColor);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BatchItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
