// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_history_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class OrderHistoryAdapter extends TypeAdapter<OrderHistory> {
  @override
  final int typeId = 4;

  @override
  OrderHistory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return OrderHistory(
      id: fields[0] as String,
      orderType: fields[1] as String,
      address: fields[2] as String?,
      latitude: fields[3] as double?,
      longitude: fields[4] as double?,
      outletName: fields[5] as String?,
      whatsappNumber: fields[6] as String,
      pickupDate: fields[7] as DateTime?,
      pickupTime: fields[8] as String?,
      timezone: fields[9] as String,
      items: (fields[10] as Map).cast<String, dynamic>(),
      totalPrice: fields[11] as double,
      currency: fields[12] as String,
      exchangeRate: fields[13] as double,
      couponCode: fields[14] as String?,
      createdAt: fields[15] as DateTime,
      status: fields[16] as String,
    );
  }

  @override
  void write(BinaryWriter writer, OrderHistory obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.orderType)
      ..writeByte(2)
      ..write(obj.address)
      ..writeByte(3)
      ..write(obj.latitude)
      ..writeByte(4)
      ..write(obj.longitude)
      ..writeByte(5)
      ..write(obj.outletName)
      ..writeByte(6)
      ..write(obj.whatsappNumber)
      ..writeByte(7)
      ..write(obj.pickupDate)
      ..writeByte(8)
      ..write(obj.pickupTime)
      ..writeByte(9)
      ..write(obj.timezone)
      ..writeByte(10)
      ..write(obj.items)
      ..writeByte(11)
      ..write(obj.totalPrice)
      ..writeByte(12)
      ..write(obj.currency)
      ..writeByte(13)
      ..write(obj.exchangeRate)
      ..writeByte(14)
      ..write(obj.couponCode)
      ..writeByte(15)
      ..write(obj.createdAt)
      ..writeByte(16)
      ..write(obj.status);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderHistoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
