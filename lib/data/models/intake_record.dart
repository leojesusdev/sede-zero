import 'package:hive/hive.dart';

class IntakeRecord {
  const IntakeRecord({
    required this.id,
    required this.amountMl,
    required this.timestamp,
    required this.dateKey,
  });

  final String id;
  final int amountMl;
  final DateTime timestamp;
  final String dateKey;
}

class IntakeRecordAdapter extends TypeAdapter<IntakeRecord> {
  @override
  final int typeId = 1;

  @override
  IntakeRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return IntakeRecord(
      id: fields[0] as String,
      amountMl: fields[1] as int,
      timestamp: fields[2] as DateTime,
      dateKey: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, IntakeRecord obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amountMl)
      ..writeByte(2)
      ..write(obj.timestamp)
      ..writeByte(3)
      ..write(obj.dateKey);
  }
}
