import 'package:uuid/uuid.dart';

import '../../core/services/storage_service.dart';
import '../../core/utils/date_helper.dart';
import '../models/intake_record.dart';
import '../models/user_settings.dart';

class HydrationRepository {
  HydrationRepository();

  final Uuid _uuid = const Uuid();

  UserSettings getSettings() {
    return StorageService.settingsBox.get(StorageService.settingsKey) ??
        const UserSettings();
  }

  Future<void> saveSettings(UserSettings settings) async {
    await StorageService.settingsBox.put(StorageService.settingsKey, settings);
  }

  Future<IntakeRecord> addRecord(int amountMl, {DateTime? at}) async {
    final timestamp = at ?? DateTime.now();
    final record = IntakeRecord(
      id: _uuid.v4(),
      amountMl: amountMl,
      timestamp: timestamp,
      dateKey: DateHelper.toDateKey(timestamp),
    );
    await StorageService.intakeBox.put(record.id, record);
    return record;
  }

  Future<void> restoreRecord(IntakeRecord record) async {
    await StorageService.intakeBox.put(record.id, record);
  }

  Future<void> deleteRecord(String id) async {
    await StorageService.intakeBox.delete(id);
  }

  Future<void> clearDate(String dateKey) async {
    final keysToDelete = StorageService.intakeBox.values
        .where((r) => r.dateKey == dateKey)
        .map((r) => r.id)
        .toList();
    await StorageService.intakeBox.deleteAll(keysToDelete);
  }

  List<IntakeRecord> getAllRecords() {
    return StorageService.intakeBox.values.toList();
  }

  List<IntakeRecord> getRecordsByDate(String dateKey) {
    final list = StorageService.intakeBox.values
        .where((r) => r.dateKey == dateKey)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  Map<String, int> getDailyTotalsMap() {
    final totals = <String, int>{};
    for (final record in StorageService.intakeBox.values) {
      totals[record.dateKey] = (totals[record.dateKey] ?? 0) + record.amountMl;
    }
    return totals;
  }

  int getTotalMlForDate(String dateKey) {
    return StorageService.intakeBox.values
        .where((r) => r.dateKey == dateKey)
        .fold(0, (sum, r) => sum + r.amountMl);
  }

  /// Conta dias consecutivos retroativos atingindo >= [dailyGoalMl].
  /// Inclui hoje se já bateu a meta; caso contrário, começa a contar a partir de ontem.
  int calculateCurrentStreak(int dailyGoalMl, Map<String, int> dailyTotals) {
    if (dailyGoalMl <= 0) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = DateHelper.toDateKey(today);

    DateTime cursor = (dailyTotals[todayKey] ?? 0) >= dailyGoalMl
        ? today
        : today.subtract(const Duration(days: 1));

    int streak = 0;
    while (true) {
      final key = DateHelper.toDateKey(cursor);
      if ((dailyTotals[key] ?? 0) >= dailyGoalMl) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  /// Maior sequência histórica registrada no banco local.
  int calculateBestStreak(int dailyGoalMl, Map<String, int> dailyTotals) {
    if (dailyGoalMl <= 0 || dailyTotals.isEmpty) return 0;

    final qualifiedDates = dailyTotals.entries
        .where((e) => e.value >= dailyGoalMl)
        .map((e) => DateHelper.fromDateKey(e.key))
        .toList()
      ..sort();

    if (qualifiedDates.isEmpty) return 0;

    int best = 1;
    int current = 1;

    for (int i = 1; i < qualifiedDates.length; i++) {
      final diff = qualifiedDates[i].difference(qualifiedDates[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > best) best = current;
      } else if (diff > 1) {
        current = 1;
      }
    }

    return best;
  }

  /// Média diária no período: soma dos volumes dividida pelo número de dias
  /// com pelo menos 1 registro nos últimos [days] dias (incluindo hoje).
  int calculateAverageDailyMl(int days, Map<String, int> dailyTotals) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int totalMl = 0;
    int activeDays = 0;

    for (int i = 0; i < days; i++) {
      final date = today.subtract(Duration(days: i));
      final key = DateHelper.toDateKey(date);
      final dayMl = dailyTotals[key] ?? 0;
      if (dayMl > 0) {
        totalMl += dayMl;
        activeDays++;
      }
    }

    if (activeDays == 0) return 0;
    return (totalMl / activeDays).round();
  }
}
