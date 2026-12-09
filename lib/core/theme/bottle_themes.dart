import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class BottleThemeSpec {
  const BottleThemeSpec({
    required this.id,
    required this.liquidTopColor,
    required this.liquidBottomColor,
    required this.waveAccentColor,
    required this.glassTintColor,
    required this.capColor,
    required this.requiresRewardAd,
  });

  final String id;
  final Color liquidTopColor;
  final Color liquidBottomColor;
  final Color waveAccentColor;
  final Color glassTintColor;
  final Color capColor;
  final bool requiresRewardAd;

  String localizedName(AppLocalizations l10n) {
    switch (id) {
      case 'minimal_cyan':
        return l10n.bottleThemeMinimalName;
      case 'arctic_crystal':
        return l10n.bottleThemeArcticName;
      case 'midnight_ocean':
        return l10n.bottleThemeMidnightName;
      case 'emerald_mint':
        return l10n.bottleThemeEmeraldName;
      case 'ocean_default':
      default:
        return l10n.bottleThemeOceanName;
    }
  }

  String localizedDescription(AppLocalizations l10n) {
    switch (id) {
      case 'minimal_cyan':
        return l10n.bottleThemeMinimalDesc;
      case 'arctic_crystal':
        return l10n.bottleThemeArcticDesc;
      case 'midnight_ocean':
        return l10n.bottleThemeMidnightDesc;
      case 'emerald_mint':
        return l10n.bottleThemeEmeraldDesc;
      case 'ocean_default':
      default:
        return l10n.bottleThemeOceanDesc;
    }
  }
}

class BottleThemes {
  BottleThemes._();

  static const String defaultId = 'ocean_default';

  static const List<BottleThemeSpec> all = [
    BottleThemeSpec(
      id: 'ocean_default',
      liquidTopColor: Color(0xFF06B6D4),
      liquidBottomColor: Color(0xFF0284C7),
      waveAccentColor: Color(0xFF38BDF8),
      glassTintColor: Color(0xFFE0F2FE),
      capColor: Color(0xFF0284C7),
      requiresRewardAd: false,
    ),
    BottleThemeSpec(
      id: 'minimal_cyan',
      liquidTopColor: Color(0xFF67E8F9),
      liquidBottomColor: Color(0xFF0891B2),
      waveAccentColor: Color(0xFFA5F3FC),
      glassTintColor: Color(0xFFCFFAFE),
      capColor: Color(0xFF0E7490),
      requiresRewardAd: true,
    ),
    BottleThemeSpec(
      id: 'arctic_crystal',
      liquidTopColor: Color(0xFF7DD3FC),
      liquidBottomColor: Color(0xFF2563EB),
      waveAccentColor: Color(0xFFBAE6FD),
      glassTintColor: Color(0xFFDBEAFE),
      capColor: Color(0xFF1D4ED8),
      requiresRewardAd: true,
    ),
    BottleThemeSpec(
      id: 'midnight_ocean',
      liquidTopColor: Color(0xFF38BDF8),
      liquidBottomColor: Color(0xFF1E3A8A),
      waveAccentColor: Color(0xFF60A5FA),
      glassTintColor: Color(0xFF1E293B),
      capColor: Color(0xFF0F172A),
      requiresRewardAd: true,
    ),
    BottleThemeSpec(
      id: 'emerald_mint',
      liquidTopColor: Color(0xFF34D399),
      liquidBottomColor: Color(0xFF0D9488),
      waveAccentColor: Color(0xFF6EE7B7),
      glassTintColor: Color(0xFFD1FAE5),
      capColor: Color(0xFF0F766E),
      requiresRewardAd: true,
    ),
  ];

  static BottleThemeSpec byId(String id) {
    return all.firstWhere(
      (t) => t.id == id,
      orElse: () => all.first,
    );
  }
}
