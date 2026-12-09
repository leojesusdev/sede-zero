import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/bottle_themes.dart';
import '../../core/utils/date_helper.dart';

class AnimatedBottleWidget extends StatefulWidget {
  const AnimatedBottleWidget({
    super.key,
    required this.currentMl,
    required this.dailyGoalMl,
    required this.bottleTheme,
  });

  final int currentMl;
  final int dailyGoalMl;
  final BottleThemeSpec bottleTheme;

  @override
  State<AnimatedBottleWidget> createState() => _AnimatedBottleWidgetState();
}

class _AnimatedBottleWidgetState extends State<AnimatedBottleWidget>
    with TickerProviderStateMixin {
  late final AnimationController _waveController;
  late final AnimationController _fillController;
  late Animation<double> _fillAnimation;
  double _currentFillRatio = 0.0;

  double get _targetRatio {
    if (widget.dailyGoalMl <= 0) return 0.0;
    return (widget.currentMl / widget.dailyGoalMl).clamp(0.0, 1.0);
  }

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _currentFillRatio = _targetRatio;
    _fillAnimation = AlwaysStoppedAnimation<double>(_currentFillRatio);
  }

  @override
  void didUpdateWidget(covariant AnimatedBottleWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newTarget = _targetRatio;
    if ((newTarget - _currentFillRatio).abs() > 0.0001) {
      final begin = _fillAnimation.value;
      _fillAnimation = Tween<double>(begin: begin, end: newTarget).animate(
        CurvedAnimation(
          parent: _fillController,
          curve: Curves.easeOutCubic,
        ),
      );
      _currentFillRatio = newTarget;
      _fillController
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final goalReached = widget.currentMl >= widget.dailyGoalMl;
    final percent = widget.dailyGoalMl > 0
        ? ((widget.currentMl / widget.dailyGoalMl) * 100).round()
        : 0;
    final remaining = (widget.dailyGoalMl - widget.currentMl).clamp(0, 999999);
    final successColor = AppTheme.successColor(context);

    final formattedCurrent = DateHelper.formatNumber(widget.currentMl, localeCode);
    final formattedGoal = DateHelper.formatNumber(widget.dailyGoalMl, localeCode);
    final formattedRemaining = DateHelper.formatNumber(remaining, localeCode);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Etiqueta de capacidade da garrafa (meta diária)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: goalReached
                ? successColor.withOpacity(0.14)
                : theme.colorScheme.primaryContainer.withOpacity(0.65),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                goalReached ? Icons.check_circle_rounded : Icons.water_drop_rounded,
                size: 16,
                color: goalReached ? successColor : theme.colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                l10n.bottleCapacity(formattedGoal),
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: goalReached
                      ? successColor
                      : theme.colorScheme.onPrimaryContainer,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Garrafa animada em CustomPainter
        SizedBox(
          width: 210,
          height: 250,
          child: AnimatedBuilder(
            animation: Listenable.merge([_waveController, _fillController]),
            builder: (context, _) {
              final fill = _fillAnimation.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size(210, 250),
                    painter: _BottlePainter(
                      fillRatio: fill,
                      wavePhase: _waveController.value * 2 * math.pi,
                      bottleTheme: widget.bottleTheme,
                      goalReached: goalReached,
                      successColor: successColor,
                      outlineColor: theme.colorScheme.outlineVariant,
                      isDark: theme.brightness == Brightness.dark,
                    ),
                  ),
                  // Texto central sobre a garrafa
                  Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$percent%',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.75,
                            color: fill > 0.52
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            shadows: fill > 0.52
                                ? const [
                                    Shadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: Offset(0, 1),
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$formattedCurrent ml',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: fill > 0.42
                                ? Colors.white.withOpacity(0.95)
                                : theme.colorScheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 12),

        // Mensagem de status abaixo da garrafa
        if (goalReached)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: successColor.withOpacity(0.16),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: successColor.withOpacity(0.45)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.emoji_events_rounded, size: 16, color: successColor),
                const SizedBox(width: 6),
                Text(
                  l10n.goalReachedBadge,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: successColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          )
        else if (widget.currentMl == 0)
          Text(
            l10n.firstGlassMotivation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          )
        else
          Text(
            l10n.remainingMl(formattedRemaining),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }
}

class _BottlePainter extends CustomPainter {
  _BottlePainter({
    required this.fillRatio,
    required this.wavePhase,
    required this.bottleTheme,
    required this.goalReached,
    required this.successColor,
    required this.outlineColor,
    required this.isDark,
  });

  final double fillRatio;
  final double wavePhase;
  final BottleThemeSpec bottleTheme;
  final bool goalReached;
  final Color successColor;
  final Color outlineColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Dimensões proporcionais da garrafa
    final capWidth = w * 0.30;
    final capHeight = h * 0.075;
    final capLeft = (w - capWidth) / 2;

    final neckWidth = w * 0.26;
    final neckTop = capHeight;
    final shoulderTop = h * 0.16;

    final bodyLeft = w * 0.16;
    final bodyRight = w * 0.84;
    final bodyBottom = h * 0.96;
    final bodyTop = h * 0.24;
    const cornerRadius = 30.0;

    // Caminho do corpo da garrafa (pescoço + ombros suaves + corpo arredondado)
    final bottlePath = Path()
      ..moveTo((w - neckWidth) / 2, neckTop)
      ..lineTo((w + neckWidth) / 2, neckTop)
      ..lineTo((w + neckWidth) / 2, shoulderTop)
      ..quadraticBezierTo(bodyRight, shoulderTop + 6, bodyRight, bodyTop + 14)
      ..lineTo(bodyRight, bodyBottom - cornerRadius)
      ..quadraticBezierTo(
        bodyRight,
        bodyBottom,
        bodyRight - cornerRadius,
        bodyBottom,
      )
      ..lineTo(bodyLeft + cornerRadius, bodyBottom)
      ..quadraticBezierTo(
        bodyLeft,
        bodyBottom,
        bodyLeft,
        bodyBottom - cornerRadius,
      )
      ..lineTo(bodyLeft, bodyTop + 14)
      ..quadraticBezierTo(bodyLeft, shoulderTop + 6, (w - neckWidth) / 2, shoulderTop)
      ..close();

    // Brilho sutil de meta atingida
    if (goalReached) {
      final glowPaint = Paint()
        ..color = successColor.withOpacity(isDark ? 0.25 : 0.20)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
      canvas.drawPath(bottlePath, glowPaint);
    }

    // Fundo translúcido do vidro
    final glassFillPaint = Paint()
      ..color = isDark
          ? bottleTheme.glassTintColor.withOpacity(0.12)
          : bottleTheme.glassTintColor.withOpacity(0.45);
    canvas.drawPath(bottlePath, glassFillPaint);

    // Preenchimento líquido recortado pelo contorno da garrafa
    canvas.save();
    canvas.clipPath(bottlePath);

    final liquidBottom = bodyBottom;
    final liquidTopLimit = bodyTop - 6;
    final effectiveFill = fillRatio == 0 ? 0.035 : fillRatio.clamp(0.035, 1.0);
    final surfaceY =
        liquidBottom - (liquidBottom - liquidTopLimit) * effectiveFill;

    final topColor = goalReached
        ? successColor.withOpacity(0.85)
        : bottleTheme.liquidTopColor;
    final bottomColor =
        goalReached ? const Color(0xFF059669) : bottleTheme.liquidBottomColor;
    final backWaveColor = goalReached
        ? successColor.withOpacity(0.45)
        : bottleTheme.waveAccentColor.withOpacity(0.48);

    // Onda secundária (fundo)
    final backWave = Path()..moveTo(bodyLeft - 10, liquidBottom + 10);
    final waveAmplitude = fillRatio == 0 || fillRatio >= 1.0 ? 2.5 : 6.0;
    for (double x = bodyLeft - 10; x <= bodyRight + 10; x += 2) {
      final normalizedX = (x - bodyLeft) / (bodyRight - bodyLeft);
      final y = surfaceY -
          2 +
          math.sin((normalizedX * 2 * math.pi) - wavePhase + 1.2) *
              (waveAmplitude * 0.85);
      backWave.lineTo(x, y);
    }
    backWave
      ..lineTo(bodyRight + 10, liquidBottom + 10)
      ..close();
    canvas.drawPath(backWave, Paint()..color = backWaveColor);

    // Onda principal (frente com gradiente vertical)
    final frontWave = Path()..moveTo(bodyLeft - 10, liquidBottom + 10);
    for (double x = bodyLeft - 10; x <= bodyRight + 10; x += 2) {
      final normalizedX = (x - bodyLeft) / (bodyRight - bodyLeft);
      final y = surfaceY +
          math.sin((normalizedX * 2 * math.pi) + wavePhase) * waveAmplitude;
      frontWave.lineTo(x, y);
    }
    frontWave
      ..lineTo(bodyRight + 10, liquidBottom + 10)
      ..close();

    final liquidGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [topColor, bottomColor],
    );
    final liquidPaint = Paint()
      ..shader = liquidGradient.createShader(
        Rect.fromLTRB(bodyLeft, liquidTopLimit, bodyRight, liquidBottom),
      );
    canvas.drawPath(frontWave, liquidPaint);

    // Reflexo vertical de vidro à esquerda
    final highlightRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(bodyLeft + 12, bodyTop + 20, 8, (bodyBottom - bodyTop) * 0.62),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      highlightRect,
      Paint()..color = Colors.white.withOpacity(isDark ? 0.14 : 0.28),
    );

    canvas.restore();

    // Contorno da garrafa
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = goalReached
          ? successColor.withOpacity(0.85)
          : (isDark
              ? Colors.white.withOpacity(0.28)
              : outlineColor.withOpacity(0.95));
    canvas.drawPath(bottlePath, strokePaint);

    // Marcações volumétricas laterais (25%, 50%, 75%)
    final tickPaint = Paint()
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = isDark
          ? Colors.white.withOpacity(0.32)
          : const Color(0xFF64748B).withOpacity(0.45);
    for (final ratio in [0.25, 0.50, 0.75]) {
      final y = liquidBottom - (liquidBottom - liquidTopLimit) * ratio;
      final tickLen = ratio == 0.50 ? 14.0 : 9.0;
      canvas.drawLine(
        Offset(bodyRight - tickLen - 6, y),
        Offset(bodyRight - 6, y),
        tickPaint,
      );
    }

    // Tampa da garrafa
    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(capLeft, 2, capWidth, capHeight),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      capRect,
      Paint()..color = goalReached ? successColor : bottleTheme.capColor,
    );
  }

  @override
  bool shouldRepaint(covariant _BottlePainter oldDelegate) {
    return oldDelegate.fillRatio != fillRatio ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.goalReached != goalReached ||
        oldDelegate.bottleTheme.id != bottleTheme.id ||
        oldDelegate.isDark != isDark;
  }
}
