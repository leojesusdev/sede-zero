import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/hydration_constants.dart';
import '../../core/utils/date_helper.dart';
import '../providers/settings_provider.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  double _weightKg = HydrationConstants.defaultWeightKg;
  String _activityLevel = 'moderate';
  int _wakeUpMinutes = HydrationConstants.defaultWakeUpMinutes;
  int _sleepMinutes = HydrationConstants.defaultSleepMinutes;
  bool _isManualGoal = false;
  late final TextEditingController _manualGoalController;

  int get _calculatedGoalMl =>
      HydrationConstants.calculateDailyGoalMl(_weightKg, _activityLevel);

  int get _effectiveGoalMl {
    if (!_isManualGoal) return _calculatedGoalMl;
    final parsed = int.tryParse(_manualGoalController.text.trim());
    if (parsed == null) return _calculatedGoalMl;
    return parsed.clamp(
      HydrationConstants.minDailyGoalMl,
      HydrationConstants.maxDailyGoalMl,
    );
  }

  @override
  void initState() {
    super.initState();
    _manualGoalController = TextEditingController(text: '$_calculatedGoalMl');
  }

  @override
  void dispose() {
    _manualGoalController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isWakeUp}) async {
    final initial = isWakeUp ? _wakeUpMinutes : _sleepMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (picked == null) return;
    final minutes = picked.hour * 60 + picked.minute;
    setState(() {
      if (isWakeUp) {
        _wakeUpMinutes = minutes;
      } else {
        _sleepMinutes = minutes;
      }
    });
  }

  Future<void> _finishOnboarding() async {
    final currentLocale = ref.read(settingsProvider).localeCode;
    await ref.read(settingsProvider.notifier).completeOnboarding(
          weightKg: _weightKg,
          activityLevel: _activityLevel,
          dailyGoalMl: _effectiveGoalMl,
          isManualGoal: _isManualGoal,
          wakeUpTimeMinutes: _wakeUpMinutes,
          sleepTimeMinutes: _sleepMinutes,
          localeCode: currentLocale,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final activeLocale = Localizations.localeOf(context).languageCode;
    final formattedGoal = DateHelper.formatNumber(_effectiveGoalMl, activeLocale);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Seletor discreto de idioma no canto superior direito
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: WidgetStateProperty.all(
                        const EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                    segments: const [
                      ButtonSegment(value: 'pt', label: Text('PT')),
                      ButtonSegment(value: 'en', label: Text('EN')),
                      ButtonSegment(value: 'es', label: Text('ES')),
                    ],
                    selected: {activeLocale},
                    onSelectionChanged: (selection) {
                      ref
                          .read(settingsProvider.notifier)
                          .updateLocale(selection.first);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Cabeçalho com ícone de gota
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.water_drop_rounded,
                    size: 36,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.onboardingTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.onboardingSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              // Card 1 — Perfil Rápido
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.onboardingProfileTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.onboardingWeightLabel,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${_weightKg.round()} kg',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _weightKg,
                        min: HydrationConstants.minWeightKg,
                        max: HydrationConstants.maxWeightKg,
                        divisions: 150,
                        onChanged: (value) {
                          setState(() {
                            _weightKg = value;
                            if (!_isManualGoal) {
                              _manualGoalController.text = '$_calculatedGoalMl';
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.onboardingActivityLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment(
                              value: 'sedentary',
                              label: Text(
                                l10n.activitySedentary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ButtonSegment(
                              value: 'moderate',
                              label: Text(
                                l10n.activityModerate,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ButtonSegment(
                              value: 'intense',
                              label: Text(
                                l10n.activityIntense,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          selected: {_activityLevel},
                          onSelectionChanged: (selection) {
                            setState(() {
                              _activityLevel = selection.first;
                              if (!_isManualGoal) {
                                _manualGoalController.text =
                                    '$_calculatedGoalMl';
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Card 2 — Rotina de Horários
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.onboardingScheduleTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _TimeTile(
                              icon: Icons.wb_sunny_outlined,
                              label: l10n.wakeUpLabel,
                              timeText: DateHelper.formatMinutesOfDay(
                                _wakeUpMinutes,
                              ),
                              onTap: () => _pickTime(isWakeUp: true),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _TimeTile(
                              icon: Icons.nights_stay_outlined,
                              label: l10n.sleepLabel,
                              timeText: DateHelper.formatMinutesOfDay(
                                _sleepMinutes,
                              ),
                              onTap: () => _pickTime(isWakeUp: false),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Card 3 — Preview da Meta Calculada
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Text(
                        l10n.onboardingGoalPreviewTitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (!_isManualGoal)
                        Text(
                          l10n.mlPerDay(formattedGoal),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.primary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        )
                      else
                        TextField(
                          controller: _manualGoalController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          decoration: InputDecoration(
                            suffixText: 'ml',
                            helperText: l10n.manualGoalHint,
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isManualGoal = !_isManualGoal;
                            if (!_isManualGoal) {
                              _manualGoalController.text = '$_calculatedGoalMl';
                            }
                          });
                        },
                        child: Text(
                          _isManualGoal
                              ? l10n.useAutomaticGoal
                              : l10n.editManually,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Botão primário
              FilledButton(
                onPressed: _finishOnboarding,
                child: Text(l10n.onboardingStartButton),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.icon,
    required this.label,
    required this.timeText,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String timeText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      timeText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
