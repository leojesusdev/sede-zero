import 'package:flutter_test/flutter_test.dart';
import 'package:hidrate_se/core/constants/hydration_constants.dart';
import 'package:hidrate_se/core/utils/date_helper.dart';
import 'package:hidrate_se/data/repositories/hydration_repository.dart';

void main() {
  group('HydrationConstants.calculateDailyGoalMl', () {
    test('calculates sedentary goal rounded to nearest 50 ml', () {
      // 70 * 35 + 0 = 2450
      expect(HydrationConstants.calculateDailyGoalMl(70, 'sedentary'), 2450);
    });

    test('adds 350 ml for moderate activity', () {
      // 70 * 35 + 350 = 2800
      expect(HydrationConstants.calculateDailyGoalMl(70, 'moderate'), 2800);
    });

    test('adds 700 ml for intense activity', () {
      // 70 * 35 + 700 = 3150
      expect(HydrationConstants.calculateDailyGoalMl(70, 'intense'), 3150);
    });

    test('clamps goal within safety limits (500..8000 ml)', () {
      expect(HydrationConstants.calculateDailyGoalMl(5, 'sedentary'), 500);
      expect(HydrationConstants.calculateDailyGoalMl(300, 'intense'), 8000);
    });
  });

  group('HydrationRepository aggregations', () {
    final repo = HydrationRepository();

    test('calculates current and best streak accurately', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final d0 = DateHelper.toDateKey(today);
      final d1 = DateHelper.toDateKey(today.subtract(const Duration(days: 1)));
      final d2 = DateHelper.toDateKey(today.subtract(const Duration(days: 2)));
      final d4 = DateHelper.toDateKey(today.subtract(const Duration(days: 4)));

      final totals = <String, int>{
        d0: 2500,
        d1: 2500,
        d2: 2600,
        d4: 3000,
      };

      expect(repo.calculateCurrentStreak(2500, totals), 3);
      expect(repo.calculateBestStreak(2500, totals), 3);
    });

    test('calculates daily average over days with at least one record', () {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final d0 = DateHelper.toDateKey(today);
      final d2 = DateHelper.toDateKey(today.subtract(const Duration(days: 2)));

      final totals = <String, int>{
        d0: 2000,
        d2: 3000,
      };

      expect(repo.calculateAverageDailyMl(7, totals), 2500);
    });
  });
}
