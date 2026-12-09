import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class QuickActionBar extends StatelessWidget {
  const QuickActionBar({
    super.key,
    required this.shortcutsMl,
    required this.onQuickAdd,
    required this.onCustomTap,
  });

  final List<int> shortcutsMl;
  final ValueChanged<int> onQuickAdd;
  final VoidCallback onCustomTap;

  IconData _iconForIndex(int index) {
    switch (index) {
      case 0:
        return Icons.local_cafe_outlined;
      case 1:
        return Icons.local_drink_outlined;
      default:
        return Icons.water_drop_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final items = shortcutsMl.length == 3 ? shortcutsMl : const [150, 250, 500];

    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          Expanded(
            child: _QuickActionChip(
              icon: _iconForIndex(i),
              label: '+ ${items[i]} ml',
              isHighlighted: i == 1,
              onTap: () {
                HapticFeedback.lightImpact();
                onQuickAdd(items[i]);
              },
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: _QuickActionChip(
            icon: Icons.add_circle_outline_rounded,
            label: l10n.quickActionOther,
            isHighlighted: false,
            accentColor: theme.colorScheme.secondary,
            onTap: () {
              HapticFeedback.selectionClick();
              onCustomTap();
            },
          ),
        ),
      ],
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.isHighlighted,
    required this.onTap,
    this.accentColor,
  });

  final IconData icon;
  final String label;
  final bool isHighlighted;
  final VoidCallback onTap;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = accentColor ?? theme.colorScheme.primary;

    return Material(
      color: isHighlighted
          ? theme.colorScheme.primary
          : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isHighlighted
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 20,
                color: isHighlighted ? theme.colorScheme.onPrimary : primary,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isHighlighted
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
