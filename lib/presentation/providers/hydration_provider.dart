import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/notification_service.dart';
import '../../core/utils/date_helper.dart';
import '../../data/models/intake_record.dart';
import '../../data/repositories/hydration_repository.dart';
import 'settings_provider.dart';

class HydrationState {
  const HydrationState({
    required this.todayKey,
    required this.todayRecords,
    required this.todayTotalMl,
    required this.currentStreak,
    required this.bestStreak,
    required this.dailyTotals,
  });

  final String todayKey;
  final List<IntakeRecord> todayRecords;
  final int todayTotalMl;
  final int currentStreak;
  final int bestStreak;
  final Map<String, int> dailyTotals;
}

final hydrationProvider =
    StateNotifierProvider<HydrationNotifier, HydrationState>((ref) {
  final repository = ref.watch(hydrationRepositoryProvider);
  final dailyGoalMl = ref.watch(settingsProvider.select((s) => s.dailyGoalMl));
  return HydrationNotifier(ref, repository, dailyGoalMl);
});

class HydrationNotifier extends StateNotifier<HydrationState> {
  HydrationNotifier(this._ref, this._repository, this._dailyGoalMl)
      : super(_buildState(_repository, _dailyGoalMl));

  final Ref _ref;
  final HydrationRepository _repository;
  final int _dailyGoalMl;

  static HydrationState _buildState(
    HydrationRepository repository,
    int dailyGoalMl,
  ) {
    final todayKey = DateHelper.todayKey();
    final todayRecords = repository.getRecordsByDate(todayKey);
    final todayTotalMl = todayRecords.fold(0, (sum, r) => sum + r.amountMl);
    final dailyTotals = repository.getDailyTotalsMap();
    final currentStreak =
        repository.calculateCurrentStreak(dailyGoalMl, dailyTotals);
    final bestStreak = repository.calculateBestStreak(dailyGoalMl, dailyTotals);

    return HydrationState(
      todayKey: todayKey,
      todayRecords: todayRecords,
      todayTotalMl: todayTotalMl,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      dailyTotals: dailyTotals,
    );
  }

  void refresh() {
    state = _buildState(_repository, _dailyGoalMl);
  }

  /// Adiciona um registro de água. Retorna `true` se esta adição fez o usuário
  /// cruzar o limiar de 100% da meta diária pela primeira vez nesta sessão.
  Future<bool> addIntake(int amountMl) async {
    final settings = _ref.read(settingsProvider);
    final wasBelowGoal = state.todayTotalMl < settings.dailyGoalMl;

    await _repository.addRecord(amountMl);
    refresh();

    final reachedGoalNow = state.todayTotalMl >= settings.dailyGoalMl;
    final justReachedGoal = wasBelowGoal && reachedGoalNow;

    if (justReachedGoal && settings.pauseRemindersOnGoal) {
      await NotificationService.rescheduleAll(
        settings,
        goalReachedToday: true,
      );
    }

    return justReachedGoal;
  }

  Future<IntakeRecord?> deleteIntake(String id) async {
    final settings = _ref.read(settingsProvider);
    final wasAtOrAboveGoal = state.todayTotalMl >= settings.dailyGoalMl;

    IntakeRecord? removed;
    for (final r in state.todayRecords) {
      if (r.id == id) {
        removed = r;
        break;
      }
    }

    await _repository.deleteRecord(id);
    refresh();

    final isNowBelowGoal = state.todayTotalMl < settings.dailyGoalMl;
    if (wasAtOrAboveGoal && isNowBelowGoal && settings.pauseRemindersOnGoal) {
      await NotificationService.rescheduleAll(
        settings,
        goalReachedToday: false,
      );
    }

    return removed;
  }

  Future<void> restoreIntake(IntakeRecord record) async {
    final settings = _ref.read(settingsProvider);
    await _repository.restoreRecord(record);
    refresh();

    if (settings.pauseRemindersOnGoal) {
      await NotificationService.rescheduleAll(
        settings,
        goalReachedToday: state.todayTotalMl >= settings.dailyGoalMl,
      );
    }
  }

  Future<void> resetToday() async {
    final settings = _ref.read(settingsProvider);
    await _repository.clearDate(DateHelper.todayKey());
    refresh();

    if (settings.pauseRemindersOnGoal) {
      await NotificationService.rescheduleAll(
        settings,
        goalReachedToday: false,
      );
    }
  }

  int averageDailyMl(int days) {
    return _repository.calculateAverageDailyMl(days, state.dailyTotals);
  }
}
