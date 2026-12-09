import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/user_settings.dart';

class NotificationService {
  NotificationService._();

  static const String _channelId = 'hydration_reminders';
  static const String _channelName = 'Lembretes de Hidratação';
  static const String _channelDescription =
      'Notificações periódicas para lembrar de beber água.';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    _configureLocalTimeZone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  static void _configureLocalTimeZone() {
    try {
      final nowOffset = DateTime.now().timeZoneOffset;
      tz.Location? matched;
      for (final location in tz.timeZoneDatabase.locations.values) {
        final locNow = tz.TZDateTime.now(location);
        if (locNow.timeZoneOffset == nowOffset) {
          matched = location;
          break;
        }
      }
      tz.setLocalLocation(matched ?? tz.UTC);
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  static Future<bool> requestPermission() async {
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  static String _resolveLanguageCode(String? localeCode) {
    final code =
        (localeCode ?? PlatformDispatcher.instance.locale.languageCode)
            .toLowerCase();
    if (code == 'pt' || code == 'en' || code == 'es') {
      return code;
    }
    return 'en';
  }

  static ({String title, String body}) _localizedContent(String langCode) {
    switch (langCode) {
      case 'pt':
        return (
          title: 'Hora de beber água! 💧',
          body: 'Mantenha sua meta diária em dia.',
        );
      case 'es':
        return (
          title: '¡Hora de beber agua! 💧',
          body: 'Mantén tu meta diaria al día.',
        );
      case 'en':
      default:
        return (
          title: 'Time to drink water! 💧',
          body: 'Stay on track with your daily goal.',
        );
    }
  }

  static Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  /// Reagenda todos os lembretes dentro da janela [wakeUpTimeMinutes]..[sleepTimeMinutes].
  ///
  /// Quando [goalReachedToday] é `true` e [UserSettings.pauseRemindersOnGoal] está ativo,
  /// os lembretes de hoje são pausados e agendados automaticamente a partir de amanhã.
  static Future<void> rescheduleAll(
    UserSettings settings, {
    bool goalReachedToday = false,
  }) async {
    if (!_initialized) return;

    await _plugin.cancelAll();

    if (!settings.notificationsEnabled || !settings.hasCompletedOnboarding) {
      return;
    }

    final start = settings.wakeUpTimeMinutes.clamp(0, 1439);
    final end = settings.sleepTimeMinutes.clamp(0, 1439);
    final interval = settings.reminderIntervalMinutes.clamp(30, 360);

    if (end <= start) return;

    final langCode = _resolveLanguageCode(settings.localeCode);
    final content = _localizedContent(langCode);

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);

    final now = tz.TZDateTime.now(tz.local);
    final skipToday = settings.pauseRemindersOnGoal && goalReachedToday;

    int notificationId = 1000;
    for (int minutes = start; minutes <= end; minutes += interval) {
      final hour = minutes ~/ 60;
      final minute = minutes % 60;

      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      if (skipToday || !scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      try {
        await _plugin.zonedSchedule(
          notificationId++,
          content.title,
          content.body,
          scheduled,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (_) {
        // Ignora falha pontual de agendamento sem interromper o restante do fluxo.
      }
    }
  }
}
