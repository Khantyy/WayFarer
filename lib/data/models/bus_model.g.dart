// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bus_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BusModelAdapter extends TypeAdapter<BusModel> {
  @override
  final int typeId = 4;

  @override
  BusModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BusModel(
      id: fields[0] as String,
      licensePlate: fields[1] as String,
      driverName: fields[2] as String,
      driverLicense: fields[3] as String,
      seatCapacity: fields[4] as int,
      status: fields[5] as BusStatus,
      totalRevenue: fields[6] as double,
      totalBookings: fields[7] as int,
      currentRoute: fields[8] as String?,
      lastMaintenance: fields[9] as DateTime,
      busModel: fields[10] as String,
      year: fields[11] as int,
    );
  }

  @override
  void write(BinaryWriter writer, BusModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.licensePlate)
      ..writeByte(2)
      ..write(obj.driverName)
      ..writeByte(3)
      ..write(obj.driverLicense)
      ..writeByte(4)
      ..write(obj.seatCapacity)
      ..writeByte(5)
      ..write(obj.status)
      ..writeByte(6)
      ..write(obj.totalRevenue)
      ..writeByte(7)
      ..write(obj.totalBookings)
      ..writeByte(8)
      ..write(obj.currentRoute)
      ..writeByte(9)
      ..write(obj.lastMaintenance)
      ..writeByte(10)
      ..write(obj.busModel)
      ..writeByte(11)
      ..write(obj.year);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BusModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BusStatusAdapter extends TypeAdapter<BusStatus> {
  @override
  final int typeId = 5;

  @override
  BusStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return BusStatus.parked;
      case 1:
        return BusStatus.onRoute;
      case 2:
        return BusStatus.maintenance;
      case 3:
        return BusStatus.outOfService;
      default:
        return BusStatus.parked;
    }
  }

  @override
  void write(BinaryWriter writer, BusStatus obj) {
    switch (obj) {
      case BusStatus.parked:
        writer.writeByte(0);
        break;
      case BusStatus.onRoute:
        writer.writeByte(1);
        break;
      case BusStatus.maintenance:
        writer.writeByte(2);
        break;
      case BusStatus.outOfService:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BusStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
