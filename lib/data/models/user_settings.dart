import 'package:hive/hive.dart';
import '../../core/constants/hydration_constants.dart';
import '../../core/theme/bottle_themes.dart';

class UserSettings {
  const UserSettings({
    this.hasCompletedOnboarding = false,
    this.localeCode,
    this.weightKg = HydrationConstants.defaultWeightKg,
    this.activityLevel = 'moderate',
    this.dailyGoalMl = 2450,
    this.isManualGoal = false,
    this.wakeUpTimeMinutes = HydrationConstants.defaultWakeUpMinutes,
    this.sleepTimeMinutes = HydrationConstants.defaultSleepMinutes,
    this.notificationsEnabled = true,
    this.reminderIntervalMinutes =
        HydrationConstants.defaultReminderIntervalMinutes,
    this.pauseRemindersOnGoal = true,
    this.quickShortcutsMl = HydrationConstants.defaultQuickShortcutsMl,
    this.themeMode = 'system',
    this.selectedBottleTheme = BottleThemes.defaultId,
    this.unlockedBottleThemes = const [BottleThemes.defaultId],
    this.lastInterstitialDateKey,
  });

  final bool hasCompletedOnboarding;
  final String? localeCode;
  final double weightKg;
  final String activityLevel;
  final int dailyGoalMl;
  final bool isManualGoal;
  final int wakeUpTimeMinutes;
  final int sleepTimeMinutes;
  final bool notificationsEnabled;
  final int reminderIntervalMinutes;
  final bool pauseRemindersOnGoal;
  final List<int> quickShortcutsMl;
  final String themeMode;
  final String selectedBottleTheme;
  final List<String> unlockedBottleThemes;
  final String? lastInterstitialDateKey;

  UserSettings copyWith({
    bool? hasCompletedOnboarding,
    String? localeCode,
    bool clearLocaleCode = false,
    double? weightKg,
    String? activityLevel,
    int? dailyGoalMl,
    bool? isManualGoal,
    int? wakeUpTimeMinutes,
    int? sleepTimeMinutes,
    bool? notificationsEnabled,
    int? reminderIntervalMinutes,
    bool? pauseRemindersOnGoal,
    List<int>? quickShortcutsMl,
    String? themeMode,
    String? selectedBottleTheme,
    List<String>? unlockedBottleThemes,
    String? lastInterstitialDateKey,
  }) {
    return UserSettings(
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      localeCode: clearLocaleCode ? null : (localeCode ?? this.localeCode),
      weightKg: weightKg ?? this.weightKg,
      activityLevel: activityLevel ?? this.activityLevel,
      dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
      isManualGoal: isManualGoal ?? this.isManualGoal,
      wakeUpTimeMinutes: wakeUpTimeMinutes ?? this.wakeUpTimeMinutes,
      sleepTimeMinutes: sleepTimeMinutes ?? this.sleepTimeMinutes,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderIntervalMinutes:
          reminderIntervalMinutes ?? this.reminderIntervalMinutes,
      pauseRemindersOnGoal: pauseRemindersOnGoal ?? this.pauseRemindersOnGoal,
      quickShortcutsMl: quickShortcutsMl ?? this.quickShortcutsMl,
      themeMode: themeMode ?? this.themeMode,
      selectedBottleTheme: selectedBottleTheme ?? this.selectedBottleTheme,
      unlockedBottleThemes: unlockedBottleThemes ?? this.unlockedBottleThemes,
      lastInterstitialDateKey:
          lastInterstitialDateKey ?? this.lastInterstitialDateKey,
    );
  }
}

class UserSettingsAdapter extends TypeAdapter<UserSettings> {
  @override
  final int typeId = 0;

  @override
  UserSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserSettings(
      hasCompletedOnboarding: fields[0] as bool? ?? false,
      localeCode: fields[1] as String?,
      weightKg: (fields[2] as num?)?.toDouble() ??
          HydrationConstants.defaultWeightKg,
      activityLevel: fields[3] as String? ?? 'moderate',
      dailyGoalMl: fields[4] as int? ?? 2450,
      isManualGoal: fields[5] as bool? ?? false,
      wakeUpTimeMinutes:
          fields[6] as int? ?? HydrationConstants.defaultWakeUpMinutes,
      sleepTimeMinutes:
          fields[7] as int? ?? HydrationConstants.defaultSleepMinutes,
      notificationsEnabled: fields[8] as bool? ?? true,
      reminderIntervalMinutes: fields[9] as int? ??
          HydrationConstants.defaultReminderIntervalMinutes,
      pauseRemindersOnGoal: fields[10] as bool? ?? true,
      quickShortcutsMl: (fields[11] as List?)?.cast<int>() ??
          HydrationConstants.defaultQuickShortcutsMl,
      themeMode: fields[12] as String? ?? 'system',
      selectedBottleTheme: fields[13] as String? ?? BottleThemes.defaultId,
      unlockedBottleThemes: (fields[14] as List?)?.cast<String>() ??
          const [BottleThemes.defaultId],
      lastInterstitialDateKey: fields[15] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserSettings obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.hasCompletedOnboarding)
      ..writeByte(1)
      ..write(obj.localeCode)
      ..writeByte(2)
      ..write(obj.weightKg)
      ..writeByte(3)
      ..write(obj.activityLevel)
      ..writeByte(4)
      ..write(obj.dailyGoalMl)
      ..writeByte(5)
      ..write(obj.isManualGoal)
      ..writeByte(6)
      ..write(obj.wakeUpTimeMinutes)
      ..writeByte(7)
      ..write(obj.sleepTimeMinutes)
      ..writeByte(8)
      ..write(obj.notificationsEnabled)
      ..writeByte(9)
      ..write(obj.reminderIntervalMinutes)
      ..writeByte(10)
      ..write(obj.pauseRemindersOnGoal)
      ..writeByte(11)
      ..write(obj.quickShortcutsMl)
      ..writeByte(12)
      ..write(obj.themeMode)
      ..writeByte(13)
      ..write(obj.selectedBottleTheme)
      ..writeByte(14)
      ..write(obj.unlockedBottleThemes)
      ..writeByte(15)
      ..write(obj.lastInterstitialDateKey);
  }
}
