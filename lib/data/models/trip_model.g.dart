// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TripModelAdapter extends TypeAdapter<TripModel> {
  @override
  final int typeId = 1;

  @override
  TripModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TripModel(
      id: fields[0] as String,
      from: fields[1] as String,
      to: fields[2] as String,
      departureTime: fields[3] as DateTime,
      arrivalTime: fields[4] as DateTime,
      fare: fields[5] as double,
      totalSeats: fields[6] as int,
      bookedSeats: (fields[7] as List).cast<String>(),
      busNumber: fields[8] as String,
      isActive: fields[9] as bool,
      distanceKm: fields[10] as double,
    );
  }

  @override
  void write(BinaryWriter writer, TripModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.from)
      ..writeByte(2)
      ..write(obj.to)
      ..writeByte(3)
      ..write(obj.departureTime)
      ..writeByte(4)
      ..write(obj.arrivalTime)
      ..writeByte(5)
      ..write(obj.fare)
      ..writeByte(6)
      ..write(obj.totalSeats)
      ..writeByte(7)
      ..write(obj.bookedSeats)
      ..writeByte(8)
      ..write(obj.busNumber)
      ..writeByte(9)
      ..write(obj.isActive)
      ..writeByte(10)
      ..write(obj.distanceKm);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
