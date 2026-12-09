class HydrationConstants {
  HydrationConstants._();

  static const double mlPerKg = 35.0;

  static const int sedentaryBonusMl = 0;
  static const int moderateBonusMl = 350;
  static const int intenseBonusMl = 700;

  static const int roundingStepMl = 50;
  static const int minDailyGoalMl = 500;
  static const int maxDailyGoalMl = 8000;

  static const int minCustomIntakeMl = 10;
  static const int maxCustomIntakeMl = 5000;

  static const double minWeightKg = 30.0;
  static const double maxWeightKg = 180.0;
  static const double defaultWeightKg = 70.0;

  static const int defaultWakeUpMinutes = 420; // 07:00
  static const int defaultSleepMinutes = 1320; // 22:00
  static const int defaultReminderIntervalMinutes = 90;

  static const List<int> reminderIntervalsMinutes = [60, 90, 120, 180];
  static const List<int> defaultQuickShortcutsMl = [150, 250, 500];
  static const List<int> customIntakeChipsMl = [100, 300, 750, 1000];

  static int activityBonusMl(String activityLevel) {
    switch (activityLevel) {
      case 'sedentary':
        return sedentaryBonusMl;
      case 'intense':
        return intenseBonusMl;
      case 'moderate':
      default:
        return moderateBonusMl;
    }
  }

  /// Calcula a meta diária com base em 35 ml/kg + bônus de atividade,
  /// arredondada para o múltiplo de 50 ml mais próximo dentro dos limites seguros.
  static int calculateDailyGoalMl(double weightKg, String activityLevel) {
    final raw = (weightKg * mlPerKg) + activityBonusMl(activityLevel);
    final rounded = ((raw / roundingStepMl).round()) * roundingStepMl;
    return rounded.clamp(minDailyGoalMl, maxDailyGoalMl);
  }
}
