// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'promo_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PromoAdapter extends TypeAdapter<Promo> {
  @override
  final int typeId = 5;

  @override
  Promo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Promo(
      id: fields[0] as String,
      code: fields[1] as String,
      title: fields[2] as String,
      description: fields[3] as String,
      discountPercent: fields[4] as int,
      discountAmount: fields[5] as double?,
      minPurchase: fields[6] as double?,
      maxDiscount: fields[7] as double?,
      validFrom: fields[8] as DateTime,
      validUntil: fields[9] as DateTime,
      isActive: fields[10] as bool,
      promoType: fields[11] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Promo obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.code)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.discountPercent)
      ..writeByte(5)
      ..write(obj.discountAmount)
      ..writeByte(6)
      ..write(obj.minPurchase)
      ..writeByte(7)
      ..write(obj.maxDiscount)
      ..writeByte(8)
      ..write(obj.validFrom)
      ..writeByte(9)
      ..write(obj.validUntil)
      ..writeByte(10)
      ..write(obj.isActive)
      ..writeByte(11)
      ..write(obj.promoType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PromoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class UserCouponAdapter extends TypeAdapter<UserCoupon> {
  @override
  final int typeId = 6;

  @override
  UserCoupon read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserCoupon(
      id: fields[0] as String,
      userId: fields[1] as String,
      promoId: fields[2] as String,
      promoCode: fields[3] as String,
      claimedAt: fields[4] as DateTime,
      isUsed: fields[5] as bool,
      usedAt: fields[6] as DateTime?,
      orderId: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserCoupon obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.userId)
      ..writeByte(2)
      ..write(obj.promoId)
      ..writeByte(3)
      ..write(obj.promoCode)
      ..writeByte(4)
      ..write(obj.claimedAt)
      ..writeByte(5)
      ..write(obj.isUsed)
      ..writeByte(6)
      ..write(obj.usedAt)
      ..writeByte(7)
      ..write(obj.orderId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserCouponAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
