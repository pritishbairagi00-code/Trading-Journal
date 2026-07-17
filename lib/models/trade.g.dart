// GENERATED CODE - DO NOT MODIFY BY HAND
// This file mirrors what `flutter pub run build_runner build` would produce
// for the @HiveType annotated Trade class. It is committed directly so the
// project builds without requiring a code-gen step, but if you change the
// Trade model, regenerate with build_runner instead of hand-editing this file.

part of 'trade.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TradeAdapter extends TypeAdapter<Trade> {
  @override
  final int typeId = 0;

  @override
  Trade read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Trade(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      symbol: fields[2] as String,
      type: fields[3] as String,
      entry: (fields[4] as num).toDouble(),
      exit: (fields[5] as num).toDouble(),
      stopLoss: (fields[6] as num).toDouble(),
      target: (fields[7] as num).toDouble(),
      quantity: (fields[8] as num).toDouble(),
      brokerage: (fields[9] as num).toDouble(),
      strategy: fields[10] as String,
      timeframe: fields[11] as String,
      emotion: fields[12] as String,
      notes: fields[13] as String,
      screenshotPath: fields[14] as String?,
      createdAt: fields[15] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Trade obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.symbol)
      ..writeByte(3)
      ..write(obj.type)
      ..writeByte(4)
      ..write(obj.entry)
      ..writeByte(5)
      ..write(obj.exit)
      ..writeByte(6)
      ..write(obj.stopLoss)
      ..writeByte(7)
      ..write(obj.target)
      ..writeByte(8)
      ..write(obj.quantity)
      ..writeByte(9)
      ..write(obj.brokerage)
      ..writeByte(10)
      ..write(obj.strategy)
      ..writeByte(11)
      ..write(obj.timeframe)
      ..writeByte(12)
      ..write(obj.emotion)
      ..writeByte(13)
      ..write(obj.notes)
      ..writeByte(14)
      ..write(obj.screenshotPath)
      ..writeByte(15)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TradeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
