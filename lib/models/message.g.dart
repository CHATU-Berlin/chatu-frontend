// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MessageAdapter extends TypeAdapter<Message> {
  @override
  final int typeId = 1;

  @override
  Message read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Message(
      id: fields[0] as String,
      owner: fields[1] as String,
      content: fields[3] as String,
      type: fields[4] as String,
      pinTitle: fields[5] as String,
      rating: fields[6] as int,
      timestamp: fields[2] as DateTime?,
      sidebarHeader: fields[7] as String?,
      sidebarCards: (fields[8] as List?)?.cast<SidebarCard>(),
      sidebarColumnOrder: (fields[9] as List?)?.cast<String>(),
      buttons: (fields[10] as List?)?.cast<Button>(),
      selectedButtonIndex: fields[11] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Message obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.owner)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.content)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.pinTitle)
      ..writeByte(6)
      ..write(obj.rating)
      ..writeByte(7)
      ..write(obj.sidebarHeader)
      ..writeByte(8)
      ..write(obj.sidebarCards)
      ..writeByte(9)
      ..write(obj.sidebarColumnOrder)
      ..writeByte(10)
      ..write(obj.buttons)
      ..writeByte(11)
      ..write(obj.selectedButtonIndex);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
