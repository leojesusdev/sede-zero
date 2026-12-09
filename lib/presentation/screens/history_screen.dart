import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helper.dart';
import '../providers/hydration_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/ad_banner_widget.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int _selectedDays = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;

    final settings = ref.watch(settingsProvider);
    final hydration = ref.watch(hydrationProvider);
    final averageMl =
        ref.read(hydrationProvider.notifier).averageDailyMl(_selectedDays);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final periodDays = List.generate(
      _selectedDays,
      (i) => today.subtract(Duration(days: _selectedDays - 1 - i)),
    );

    final hasAnyData = periodDays.any(
      (date) => (hydration.dailyTotals[DateHelper.toDateKey(date)] ?? 0) > 0,
    );

    final formattedAverage = DateHelper.formatNumber(averageMl, localeCode);
    final formattedGoal =
        DateHelper.formatNumber(settings.dailyGoalMl, localeCode);
    final successColor = AppTheme.successColor(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.navHistory,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SegmentedButton<int>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: 7,
                                label: Text(l10n.historyWeekTab),
                              ),
                              ButtonSegment(
                                value: 30,
                                label: Text(l10n.historyMonthTab),
                              ),
                            ],
                            selected: {_selectedDays},
                            onSelectionChanged: (selection) {
                              setState(() => _selectedDays = selection.first);
                            },
                          ),
                          const SizedBox(height: 16),

                          // Grid 2 colunas — Média Diária e Melhor Sequência
                          Row(
                            children: [
                              Expanded(
                                child: _MetricCard(
                                  icon: Icons.water_drop_outlined,
                                  label: l10n.dailyAverageLabel,
                                  value: '$formattedAverage ml',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _MetricCard(
                                  icon: Icons.local_fire_department_outlined,
                                  label: l10n.bestStreakLabel,
                                  value: l10n.streakDays(hydration.bestStreak),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (!hasAnyData)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      sliver: SliverToBoxAdapter(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 36,
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.bar_chart_rounded,
                                  size: 48,
                                  color: theme.colorScheme.primary
                                      .withOpacity(0.55),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n.historyEmptyMessage,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    )
                  else ...[
                    // Gráfico de Barras com linha tracejada da Meta Diária
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      sliver: SliverToBoxAdapter(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _selectedDays == 7
                                          ? l10n.historyWeekTab
                                          : l10n.historyMonthTab,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      l10n.dailyGoalLineLabel(formattedGoal),
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                SizedBox(
                                  height: 185,
                                  child: _HydrationBarChart(
                                    dates: periodDays,
                                    dailyTotals: hydration.dailyTotals,
                                    dailyGoalMl: settings.dailyGoalMl,
                                    localeCode: localeCode,
                                    successColor: successColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Lista de Resumo por Dia (mais recente primeiro)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      sliver: SliverToBoxAdapter(
                        child: Text(
                          l10n.dailySummaryTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      sliver: SliverList.separated(
                        itemCount: periodDays.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final date = periodDays[periodDays.length - 1 - index];
                          final key = DateHelper.toDateKey(date);
                          final totalMl = hydration.dailyTotals[key] ?? 0;
                          final metGoal = totalMl >= settings.dailyGoalMl;
                          final formattedTotal =
                              DateHelper.formatNumber(totalMl, localeCode);

                          return Card(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: ListTile(
                              dense: true,
                              title: Text(
                                DateHelper.formatShortDate(date, localeCode),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '$formattedTotal ml / $formattedGoal ml',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: metGoal
                                      ? successColor.withOpacity(0.15)
                                      : theme.colorScheme
                                          .surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  metGoal
                                      ? l10n.statusGoalMet
                                      : l10n.statusPartial,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: metGoal
                                        ? successColor
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: theme.colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HydrationBarChart extends StatelessWidget {
  const _HydrationBarChart({
    required this.dates,
    required this.dailyTotals,
    required this.dailyGoalMl,
    required this.localeCode,
    required this.successColor,
  });

  final List<DateTime> dates;
  final Map<String, int> dailyTotals;
  final int dailyGoalMl;
  final String localeCode;
  final Color successColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxRecord = dates.fold<int>(
      dailyGoalMl,
      (prev, d) => math.max(prev, dailyTotals[DateHelper.toDateKey(d)] ?? 0),
    );
    final maxY = math.max(maxRecord, 100) * 1.15;
    final goalFraction = (dailyGoalMl / maxY).clamp(0.0, 1.0);
    final isWeek = dates.length <= 7;

    return LayoutBuilder(
      builder: (context, constraints) {
        const labelHeight = 24.0;
        final chartHeight = constraints.maxHeight - labelHeight;
        final goalLineBottom = chartHeight * goalFraction;

        return Stack(
          children: [
            // Linha tracejada horizontal indicando a meta diária
            Positioned(
              left: 0,
              right: 0,
              bottom: labelHeight + goalLineBottom,
              child: CustomPaint(
                size: Size(constraints.maxWidth, 1.5),
                painter: _DashedLinePainter(
                  color: theme.colorScheme.primary.withOpacity(0.55),
                ),
              ),
            ),

            // Barras + rótulos do eixo X
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(dates.length, (i) {
                final date = dates[i];
                final total = dailyTotals[DateHelper.toDateKey(date)] ?? 0;
                final barRatio = (total / maxY).clamp(0.0, 1.0);
                final metGoal = total >= dailyGoalMl;
                final showLabel =
                    isWeek || i == 0 || i == dates.length - 1 || i % 5 == 0;
                final labelText = isWeek
                    ? DateHelper.formatWeekdayShort(date, localeCode)
                    : '${date.day}';

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: chartHeight,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                            width: isWeek ? 22 : 6,
                            height: math.max(
                              total > 0 ? 4.0 : 2.0,
                              chartHeight * barRatio,
                            ),
                            decoration: BoxDecoration(
                              color: total == 0
                                  ? theme.colorScheme.outlineVariant
                                      .withOpacity(0.6)
                                  : (metGoal
                                      ? successColor
                                      : theme.colorScheme.primary
                                          .withOpacity(0.55)),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(isWeek ? 8 : 3),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: labelHeight,
                        child: Center(
                          child: showLabel
                              ? Text(
                                  labelText,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontSize: isWeek ? 11 : 10,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(math.min(startX + dashWidth, size.width), 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
