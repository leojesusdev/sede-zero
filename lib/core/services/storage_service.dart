import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/intake_record.dart';
import '../../data/models/user_settings.dart';

class StorageService {
  StorageService._();

  static const String settingsBoxName = 'settings_box';
  static const String settingsKey = 'current_settings';
  static const String intakeBoxName = 'intake_records';

  static late Box<UserSettings> settingsBox;
  static late Box<IntakeRecord> intakeBox;

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(UserSettingsAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(IntakeRecordAdapter());
    }

    settingsBox = await Hive.openBox<UserSettings>(settingsBoxName);
    intakeBox = await Hive.openBox<IntakeRecord>(intakeBoxName);
  }
}
