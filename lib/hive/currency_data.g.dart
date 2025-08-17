// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CurrencyDataAdapter extends TypeAdapter<CurrencyData> {
  @override
  final int typeId = 0;

  @override
  CurrencyData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CurrencyData(
      countryName: fields[0] as String,
      currencyCode: fields[1] as String,
      currencyName: fields[2] as String,
      currencySymbol: fields[3] as String,
      flag: fields[4] as String,
      currentRate: fields[5] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, CurrencyData obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.countryName)
      ..writeByte(1)
      ..write(obj.currencyCode)
      ..writeByte(2)
      ..write(obj.currencyName)
      ..writeByte(3)
      ..write(obj.currencySymbol)
      ..writeByte(4)
      ..write(obj.flag)
      ..writeByte(5)
      ..write(obj.currentRate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CurrencyDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
