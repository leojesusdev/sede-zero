import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/hydration_constants.dart';
import '../../core/services/notification_service.dart';
import '../../core/utils/date_helper.dart';
import '../../data/models/user_settings.dart';
import '../../data/repositories/hydration_repository.dart';

final hydrationRepositoryProvider = Provider<HydrationRepository>((ref) {
  return HydrationRepository();
});

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, UserSettings>((ref) {
  final repository = ref.watch(hydrationRepositoryProvider);
  return SettingsNotifier(repository);
});

class SettingsNotifier extends StateNotifier<UserSettings> {
  SettingsNotifier(this._repository) : super(_repository.getSettings());

  final HydrationRepository _repository;

  Future<void> _saveAndSyncNotifications(
    UserSettings updated, {
    bool rescheduleNotifications = false,
  }) async {
    state = updated;
    await _repository.saveSettings(updated);
    if (rescheduleNotifications) {
      final todayTotal = _repository.getTotalMlForDate(DateHelper.todayKey());
      await NotificationService.rescheduleAll(
        updated,
        goalReachedToday: todayTotal >= updated.dailyGoalMl,
      );
    }
  }

  Future<void> completeOnboarding({
    required double weightKg,
    required String activityLevel,
    required int dailyGoalMl,
    required bool isManualGoal,
    required int wakeUpTimeMinutes,
    required int sleepTimeMinutes,
    String? localeCode,
  }) async {
    await NotificationService.requestPermission();
    final updated = state.copyWith(
      hasCompletedOnboarding: true,
      weightKg: weightKg,
      activityLevel: activityLevel,
      dailyGoalMl: dailyGoalMl.clamp(
        HydrationConstants.minDailyGoalMl,
        HydrationConstants.maxDailyGoalMl,
      ),
      isManualGoal: isManualGoal,
      wakeUpTimeMinutes: wakeUpTimeMinutes,
      sleepTimeMinutes: sleepTimeMinutes,
      localeCode: localeCode,
    );
    await _saveAndSyncNotifications(updated, rescheduleNotifications: true);
  }

  Future<void> updateGoal({
    required double weightKg,
    required String activityLevel,
    required int dailyGoalMl,
    required bool isManualGoal,
  }) async {
    final updated = state.copyWith(
      weightKg: weightKg,
      activityLevel: activityLevel,
      dailyGoalMl: dailyGoalMl.clamp(
        HydrationConstants.minDailyGoalMl,
        HydrationConstants.maxDailyGoalMl,
      ),
      isManualGoal: isManualGoal,
    );
    await _saveAndSyncNotifications(updated, rescheduleNotifications: true);
  }

  Future<void> updateQuickShortcuts(List<int> shortcuts) async {
    if (shortcuts.length != 3) return;
    final sanitized = shortcuts
        .map((v) => v.clamp(
              HydrationConstants.minCustomIntakeMl,
              HydrationConstants.maxCustomIntakeMl,
            ))
        .toList();
    await _saveAndSyncNotifications(
      state.copyWith(quickShortcutsMl: sanitized),
    );
  }

  Future<void> updateNotificationsEnabled(bool enabled) async {
    if (enabled) {
      await NotificationService.requestPermission();
    }
    await _saveAndSyncNotifications(
      state.copyWith(notificationsEnabled: enabled),
      rescheduleNotifications: true,
    );
  }

  Future<void> updateReminderInterval(int minutes) async {
    await _saveAndSyncNotifications(
      state.copyWith(reminderIntervalMinutes: minutes),
      rescheduleNotifications: true,
    );
  }

  Future<void> updateSchedule({
    required int wakeUpTimeMinutes,
    required int sleepTimeMinutes,
  }) async {
    await _saveAndSyncNotifications(
      state.copyWith(
        wakeUpTimeMinutes: wakeUpTimeMinutes,
        sleepTimeMinutes: sleepTimeMinutes,
      ),
      rescheduleNotifications: true,
    );
  }

  Future<void> updatePauseRemindersOnGoal(bool pause) async {
    await _saveAndSyncNotifications(
      state.copyWith(pauseRemindersOnGoal: pause),
      rescheduleNotifications: true,
    );
  }

  Future<void> updateLocale(String? localeCode) async {
    final updated = localeCode == null
        ? state.copyWith(clearLocaleCode: true)
        : state.copyWith(localeCode: localeCode);
    await _saveAndSyncNotifications(updated, rescheduleNotifications: true);
  }

  Future<void> updateThemeMode(String themeMode) async {
    await _saveAndSyncNotifications(state.copyWith(themeMode: themeMode));
  }

  Future<void> selectBottleTheme(String themeId) async {
    if (!state.unlockedBottleThemes.contains(themeId)) return;
    await _saveAndSyncNotifications(
      state.copyWith(selectedBottleTheme: themeId),
    );
  }

  Future<void> unlockAndSelectBottleTheme(String themeId) async {
    final updatedList = List<String>.from(state.unlockedBottleThemes);
    if (!updatedList.contains(themeId)) {
      updatedList.add(themeId);
    }
    await _saveAndSyncNotifications(
      state.copyWith(
        unlockedBottleThemes: updatedList,
        selectedBottleTheme: themeId,
      ),
    );
  }

  Future<void> markInterstitialShownToday() async {
    await _saveAndSyncNotifications(
      state.copyWith(lastInterstitialDateKey: DateHelper.todayKey()),
    );
  }

  ThemeMode get flutterThemeMode {
    switch (state.themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
