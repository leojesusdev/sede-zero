import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/ad_service.dart';
import '../../core/theme/bottle_themes.dart';
import '../../core/utils/date_helper.dart';
import '../providers/hydration_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/ad_banner_widget.dart';
import '../widgets/animated_bottle_widget.dart';
import '../widgets/custom_intake_sheet.dart';
import '../widgets/quick_action_bar.dart';
import '../widgets/theme_selector_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Future<void> _handleAddIntake(int amountMl) async {
    final justReachedGoal =
        await ref.read(hydrationProvider.notifier).addIntake(amountMl);

    if (!justReachedGoal) return;

    // Aguarda a animação da garrafa concluir o preenchimento (650 ms)
    // antes de verificar o gatilho único diário do anúncio Intersticial.
    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;

    final settings = ref.read(settingsProvider);
    final todayKey = DateHelper.todayKey();
    if (settings.lastInterstitialDateKey != todayKey) {
      final shown = await AdService.showInterstitialIfAvailable();
      if (shown) {
        await ref.read(settingsProvider.notifier).markInterstitialShownToday();
      }
    }
  }

  Future<void> _openCustomIntake() async {
    final amount = await CustomIntakeBottomSheet.show(context);
    if (amount != null) {
      await _handleAddIntake(amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;

    final settings = ref.watch(settingsProvider);
    final hydration = ref.watch(hydrationProvider);
    final bottleTheme = BottleThemes.byId(settings.selectedBottleTheme);

    final todayHeader = DateHelper.formatTodayHeader(
      DateTime.now(),
      localeCode,
      l10n.todayPrefix,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  // Header compacto: data + badge streak + estilos da garrafa
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              todayHeader,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🔥', style: TextStyle(fontSize: 14)),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.streakDays(hydration.currentStreak),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: () =>
                                ThemeSelectorBottomSheet.show(context),
                            tooltip: l10n.bottleStylesTitle,
                            icon: const Icon(Icons.palette_outlined, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Área Central — Garrafa Animada
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                    sliver: SliverToBoxAdapter(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 22,
                          ),
                          child: AnimatedBottleWidget(
                            currentMl: hydration.todayTotalMl,
                            dailyGoalMl: settings.dailyGoalMl,
                            bottleTheme: bottleTheme,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Barra de Atalhos Rápidos
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                    sliver: SliverToBoxAdapter(
                      child: QuickActionBar(
                        shortcutsMl: settings.quickShortcutsMl,
                        onQuickAdd: _handleAddIntake,
                        onCustomTap: _openCustomIntake,
                      ),
                    ),
                  ),

                  // Título "Registros de hoje"
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        l10n.todayRecordsTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),

                  // Lista de registros de hoje
                  if (hydration.todayRecords.isEmpty)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      sliver: SliverToBoxAdapter(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              l10n.todayRecordsEmpty,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      sliver: SliverList.separated(
                        itemCount: hydration.todayRecords.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final record = hydration.todayRecords[index];
                          final timeText =
                              DateHelper.formatTime24h(record.timestamp);
                          final formattedMl = DateHelper.formatNumber(
                            record.amountMl,
                            localeCode,
                          );

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Icon(
                                  Icons.water_drop_rounded,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              title: Text(
                                '$formattedMl ml',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              subtitle: Text(
                                timeText,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              trailing: IconButton(
                                tooltip: l10n.deleteRecordTooltip,
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                onPressed: () async {
                                  final removed = await ref
                                      .read(hydrationProvider.notifier)
                                      .deleteIntake(record.id);
                                  if (removed == null || !context.mounted) {
                                    return;
                                  }
                                  ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.recordDeleted),
                                        action: SnackBarAction(
                                          label: l10n.undo,
                                          onPressed: () {
                                            ref
                                                .read(
                                                  hydrationProvider.notifier,
                                                )
                                                .restoreIntake(removed);
                                          },
                                        ),
                                      ),
                                    );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            // Banner AdMob fixo acima da BottomNavigationBar
            const AdBannerWidget(),
          ],
        ),
      ),
    );
  }
}
