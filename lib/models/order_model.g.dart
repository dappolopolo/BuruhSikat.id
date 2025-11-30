// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OrderAdapter extends TypeAdapter<Order> {
  @override
  final int typeId = 3;

  @override
  Order read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Order(
      id: fields[0] as String,
      userId: fields[1] as String,
      serviceId: fields[2] as String,
      serviceName: fields[3] as String,
      servicePrice: fields[4] as double,
      quantity: fields[5] as int,
      totalPrice: fields[6] as double,
      status: fields[7] as String,
      pickupAddress: fields[8] as String,
      pickupLatitude: fields[9] as double,
      pickupLongitude: fields[10] as double,
      notes: fields[11] as String?,
      createdAt: fields[12] as DateTime,
      pickedUpAt: fields[13] as DateTime?,
      processedAt: fields[14] as DateTime?,
      completedAt: fields[15] as DateTime?,
      deliveredAt: fields[16] as DateTime?,
      paymentMethod: fields[17] as String?,
      isPaid: fields[18] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Order obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.serviceId)
      ..writeByte(3)
      ..write(obj.serviceName)
      ..writeByte(4)
      ..write(obj.servicePrice)
      ..writeByte(5)
      ..write(obj.quantity)
      ..writeByte(6)
      ..write(obj.totalPrice)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.pickupAddress)
      ..writeByte(9)
      ..write(obj.pickupLatitude)
      ..writeByte(10)
      ..write(obj.pickupLongitude)
      ..writeByte(11)
      ..write(obj.notes)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.pickedUpAt)
      ..writeByte(14)
      ..write(obj.processedAt)
      ..writeByte(15)
      ..write(obj.completedAt)
      ..writeByte(16)
      ..write(obj.deliveredAt)
      ..writeByte(17)
      ..write(obj.paymentMethod)
      ..writeByte(18)
      ..write(obj.isPaid);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
