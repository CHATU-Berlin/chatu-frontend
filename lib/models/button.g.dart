// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'button.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ButtonAdapter extends TypeAdapter<Button> {
  @override
  final int typeId = 4;

  @override
  Button read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Button(
      index: fields[0] as int,
      title: fields[1] as String,
      payload: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Button obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.index)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.payload);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ButtonAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
