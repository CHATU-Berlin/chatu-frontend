// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sidebar_card.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SidebarCardAdapter extends TypeAdapter<SidebarCard> {
  @override
  final int typeId = 3;

  @override
  SidebarCard read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SidebarCard(
      imgUrl: fields[0] as String?,
      url: fields[1] as String?,
      cardDescription: fields[2] as String?,
      table: (fields[3] as Map?)?.cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, SidebarCard obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.imgUrl)
      ..writeByte(1)
      ..write(obj.url)
      ..writeByte(2)
      ..write(obj.cardDescription)
      ..writeByte(3)
      ..write(obj.table);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SidebarCardAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
