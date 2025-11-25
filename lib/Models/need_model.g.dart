// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'need_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NeedAdapter extends TypeAdapter<Need> {
  @override
  final int typeId = 1;

  @override
  Need read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Need(
      title: fields[0] as String,
      description: fields[1] as String,
      priority: fields[2] as String,
      reminderDate: fields[3] as DateTime,
      isDone: fields[4] as bool,
      costEstimated: fields[5] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, Need obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.priority)
      ..writeByte(3)
      ..write(obj.reminderDate)
      ..writeByte(4)
      ..write(obj.isDone)
      ..writeByte(5)
      ..write(obj.costEstimated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NeedAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
