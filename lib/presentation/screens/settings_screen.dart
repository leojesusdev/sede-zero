import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/hydration_constants.dart';
import '../../core/theme/bottle_themes.dart';
import '../../core/utils/date_helper.dart';
import '../providers/hydration_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/theme_selector_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _intervalLabel(AppLocalizations l10n, int minutes) {
    switch (minutes) {
      case 60:
        return l10n.interval60;
      case 120:
        return l10n.interval120;
      case 180:
        return l10n.interval180;
      case 90:
      default:
        return l10n.interval90;
    }
  }

  String _languageLabel(AppLocalizations l10n, String? localeCode) {
    switch (localeCode) {
      case 'pt':
        return l10n.languagePt;
      case 'en':
        return l10n.languageEn;
      case 'es':
        return l10n.languageEs;
      default:
        return l10n.languageAuto;
    }
  }

  String _themeLabel(AppLocalizations l10n, String mode) {
    switch (mode) {
      case 'light':
        return l10n.themeLight;
      case 'dark':
        return l10n.themeDark;
      default:
        return l10n.themeSystem;
    }
  }

  Future<void> _showEditGoalDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.read(settingsProvider);
    double weight = settings.weightKg;
    String activity = settings.activityLevel;
    bool isManual = settings.isManualGoal;
    final controller = TextEditingController(text: '${settings.dailyGoalMl}');

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final autoGoal =
                HydrationConstants.calculateDailyGoalMl(weight, activity);

            return AlertDialog(
              title: Text(l10n.editGoalDialogTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.onboardingWeightLabel),
                        Text(
                          '${weight.round()} kg',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    Slider(
                      value: weight,
                      min: HydrationConstants.minWeightKg,
                      max: HydrationConstants.maxWeightKg,
                      divisions: 150,
                      onChanged: (v) {
                        setDialogState(() {
                          weight = v;
                          if (!isManual) {
                            controller.text =
                                '${HydrationConstants.calculateDailyGoalMl(weight, activity)}';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: activity,
                      decoration: InputDecoration(
                        labelText: l10n.onboardingActivityLabel,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'sedentary',
                          child: Text(l10n.activitySedentary),
                        ),
                        DropdownMenuItem(
                          value: 'moderate',
                          child: Text(l10n.activityModerate),
                        ),
                        DropdownMenuItem(
                          value: 'intense',
                          child: Text(l10n.activityIntense),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;
                        setDialogState(() {
                          activity = value;
                          if (!isManual) {
                            controller.text =
                                '${HydrationConstants.calculateDailyGoalMl(weight, activity)}';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.editManually),
                      value: isManual,
                      onChanged: (v) {
                        setDialogState(() {
                          isManual = v;
                          if (!isManual) {
                            controller.text = '$autoGoal';
                          }
                        });
                      },
                    ),
                    if (isManual)
                      TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: InputDecoration(
                          suffixText: 'ml',
                          helperText: l10n.manualGoalHint,
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '$autoGoal ml',
                          textAlign: TextAlign.center,
                          style: Theme.of(ctx)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n.cancelButton),
                ),
                FilledButton(
                  onPressed: () {
                    final parsed = int.tryParse(controller.text.trim());
                    final goal = isManual && parsed != null
                        ? parsed.clamp(
                            HydrationConstants.minDailyGoalMl,
                            HydrationConstants.maxDailyGoalMl,
                          )
                        : autoGoal;
                    ref.read(settingsProvider.notifier).updateGoal(
                          weightKg: weight,
                          activityLevel: activity,
                          dailyGoalMl: goal,
                          isManualGoal: isManual,
                        );
                    Navigator.of(ctx).pop();
                  },
                  child: Text(l10n.saveButton),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
  }

  Future<void> _showEditShortcutsDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(settingsProvider).quickShortcutsMl;
    final controllers = [
      TextEditingController(text: '${current[0]}'),
      TextEditingController(text: '${current[1]}'),
      TextEditingController(text: '${current[2]}'),
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.editShortcutsDialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return Padding(
              padding: EdgeInsets.only(bottom: i < 2 ? 12 : 0),
              child: TextField(
                controller: controllers[i],
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                decoration: InputDecoration(
                  labelText: l10n.shortcutLabel(i + 1),
                  suffixText: 'ml',
                ),
              ),
            );
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () {
              final values = List.generate(3, (i) {
                final parsed = int.tryParse(controllers[i].text.trim());
                return (parsed ?? current[i]).clamp(
                  HydrationConstants.minCustomIntakeMl,
                  HydrationConstants.maxCustomIntakeMl,
                );
              });
              ref
                  .read(settingsProvider.notifier)
                  .updateQuickShortcuts(values);
              Navigator.of(ctx).pop();
            },
            child: Text(l10n.saveButton),
          ),
        ],
      ),
    );

    for (final c in controllers) {
      c.dispose();
    }
  }

  Future<void> _pickScheduleTime(
    BuildContext context,
    WidgetRef ref, {
    required bool isWakeUp,
  }) async {
    final settings = ref.read(settingsProvider);
    final initial =
        isWakeUp ? settings.wakeUpTimeMinutes : settings.sleepTimeMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (picked == null) return;
    final minutes = picked.hour * 60 + picked.minute;
    await ref.read(settingsProvider.notifier).updateSchedule(
          wakeUpTimeMinutes: isWakeUp ? minutes : settings.wakeUpTimeMinutes,
          sleepTimeMinutes: isWakeUp ? settings.sleepTimeMinutes : minutes,
        );
  }

  Future<void> _showIntervalSheet(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(settingsProvider).reminderIntervalMinutes;

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: HydrationConstants.reminderIntervalsMinutes.map((minutes) {
            return RadioListTile<int>(
              value: minutes,
              groupValue: current,
              title: Text(_intervalLabel(l10n, minutes)),
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(settingsProvider.notifier)
                      .updateReminderInterval(value);
                }
                Navigator.of(ctx).pop();
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _showLanguageSheet(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(settingsProvider).localeCode;
    final options = <(String?, String)>[
      (null, l10n.languageAuto),
      ('pt', l10n.languagePt),
      ('en', l10n.languageEn),
      ('es', l10n.languageEs),
    ];

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((entry) {
            return RadioListTile<String?>(
              value: entry.$1,
              groupValue: current,
              title: Text(entry.$2),
              onChanged: (value) {
                ref.read(settingsProvider.notifier).updateLocale(value);
                Navigator.of(ctx).pop();
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _showThemeSheet(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(settingsProvider).themeMode;
    final options = <(String, String)>[
      ('system', l10n.themeSystem),
      ('light', l10n.themeLight),
      ('dark', l10n.themeDark),
    ];

    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: options.map((entry) {
            return RadioListTile<String>(
              value: entry.$1,
              groupValue: current,
              title: Text(entry.$2),
              onChanged: (value) {
                if (value != null) {
                  ref.read(settingsProvider.notifier).updateThemeMode(value);
                }
                Navigator.of(ctx).pop();
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _confirmResetToday(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsResetTodayConfirmTitle),
        content: Text(l10n.settingsResetTodayConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.resetButton),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(hydrationProvider.notifier).resetToday();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.todayDataResetMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final settings = ref.watch(settingsProvider);

    final formattedGoal =
        DateHelper.formatNumber(settings.dailyGoalMl, localeCode);
    final bottleSpec = BottleThemes.byId(settings.selectedBottleTheme);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text(
              l10n.navSettings,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 20),

            // Seção 1 — Minha Meta
            _SectionHeader(title: l10n.settingsSectionGoal),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
                    title: Text(l10n.settingsDailyGoal),
                    subtitle: Text(l10n.settingsDailyGoalSubtitle),
                    trailing: Text(
                      '$formattedGoal ml',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    onTap: () => _showEditGoalDialog(context, ref),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.bolt_outlined),
                    title: Text(l10n.settingsQuickShortcuts),
                    subtitle: Text(
                      settings.quickShortcutsMl
                          .map((v) => '+$v ml')
                          .join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _showEditShortcutsDialog(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Seção 2 — Lembretes Inteligentes
            _SectionHeader(title: l10n.settingsSectionReminders),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: Text(l10n.settingsEnableNotifications),
                    value: settings.notificationsEnabled,
                    onChanged: (v) => ref
                        .read(settingsProvider.notifier)
                        .updateNotificationsEnabled(v),
                  ),
                  const Divider(),
                  ListTile(
                    enabled: settings.notificationsEnabled,
                    leading: const Icon(Icons.schedule_outlined),
                    title: Text(l10n.settingsReminderInterval),
                    trailing: Text(
                      _intervalLabel(l10n, settings.reminderIntervalMinutes),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    onTap: () => _showIntervalSheet(context, ref),
                  ),
                  const Divider(),
                  ListTile(
                    enabled: settings.notificationsEnabled,
                    leading: const Icon(Icons.wb_sunny_outlined),
                    title: Text(l10n.wakeUpLabel),
                    trailing: Text(
                      DateHelper.formatMinutesOfDay(settings.wakeUpTimeMinutes),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () =>
                        _pickScheduleTime(context, ref, isWakeUp: true),
                  ),
                  const Divider(),
                  ListTile(
                    enabled: settings.notificationsEnabled,
                    leading: const Icon(Icons.nights_stay_outlined),
                    title: Text(l10n.sleepLabel),
                    trailing: Text(
                      DateHelper.formatMinutesOfDay(settings.sleepTimeMinutes),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: () =>
                        _pickScheduleTime(context, ref, isWakeUp: false),
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: const Icon(Icons.do_not_disturb_on_outlined),
                    title: Text(l10n.settingsPauseOnGoal),
                    subtitle: Text(l10n.settingsPauseOnGoalSubtitle),
                    value: settings.pauseRemindersOnGoal,
                    onChanged: settings.notificationsEnabled
                        ? (v) => ref
                            .read(settingsProvider.notifier)
                            .updatePauseRemindersOnGoal(v)
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Seção 3 — Personalização, Idioma e Aparência
            _SectionHeader(title: l10n.settingsSectionAppearance),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.language_rounded),
                    title: Text(l10n.settingsLanguage),
                    trailing: Text(
                      _languageLabel(l10n, settings.localeCode),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    onTap: () => _showLanguageSheet(context, ref),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.contrast_rounded),
                    title: Text(l10n.settingsTheme),
                    trailing: Text(
                      _themeLabel(l10n, settings.themeMode),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    onTap: () => _showThemeSheet(context, ref),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: Text(l10n.settingsBottleStyles),
                    subtitle: Text(bottleSpec.localizedName(l10n)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => ThemeSelectorBottomSheet.show(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Seção 4 — Dados
            _SectionHeader(title: l10n.settingsSectionData),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.refresh_rounded,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  l10n.settingsResetToday,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => _confirmResetToday(context, ref),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
