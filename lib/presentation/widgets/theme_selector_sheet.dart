import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/ad_service.dart';
import '../../core/theme/bottle_themes.dart';
import '../providers/settings_provider.dart';

class ThemeSelectorBottomSheet extends ConsumerStatefulWidget {
  const ThemeSelectorBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ThemeSelectorBottomSheet(),
    );
  }

  @override
  ConsumerState<ThemeSelectorBottomSheet> createState() =>
      _ThemeSelectorBottomSheetState();
}

class _ThemeSelectorBottomSheetState
    extends ConsumerState<ThemeSelectorBottomSheet> {
  bool _loadingAd = false;

  void _handleThemeTap(BottleThemeSpec spec, bool isUnlocked) {
    final l10n = AppLocalizations.of(context)!;

    if (isUnlocked) {
      ref.read(settingsProvider.notifier).selectBottleTheme(spec.id);
      return;
    }

    if (_loadingAd) return;
    setState(() => _loadingAd = true);

    AdService.showRewardedAd(
      onRewardEarned: () async {
        await ref
            .read(settingsProvider.notifier)
            .unlockAndSelectBottleTheme(spec.id);
        if (!mounted) return;
        setState(() => _loadingAd = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.themeUnlockedMessage(spec.localizedName(l10n))),
          ),
        );
      },
      onAdUnavailable: () {
        if (!mounted) return;
        setState(() => _loadingAd = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adUnavailableMessage)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.bottleStylesTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.bottleStylesSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (_loadingAd) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: BottleThemes.all.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.22,
              ),
              itemBuilder: (context, index) {
                final spec = BottleThemes.all[index];
                final isUnlocked = !spec.requiresRewardAd ||
                    settings.unlockedBottleThemes.contains(spec.id);
                final isSelected = settings.selectedBottleTheme == spec.id;

                return Material(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () => _handleThemeTap(spec, isUnlocked),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      spec.liquidTopColor,
                                      spec.liquidBottomColor,
                                    ],
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: Colors.white,
                                      )
                                    : (!isUnlocked
                                        ? const Icon(
                                            Icons.lock_rounded,
                                            size: 16,
                                            color: Colors.white,
                                          )
                                        : null),
                              ),
                              const Spacer(),
                              if (!isUnlocked)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.play_circle_outline_rounded,
                                        size: 13,
                                        color:
                                            theme.colorScheme.onPrimaryContainer,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        l10n.adBadge,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: theme
                                              .colorScheme.onPrimaryContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            spec.localizedName(l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isUnlocked
                                ? spec.localizedDescription(l10n)
                                : l10n.unlockFreeWithAd,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isUnlocked
                                  ? theme.colorScheme.onSurfaceVariant
                                  : theme.colorScheme.primary,
                              fontWeight:
                                  isUnlocked ? FontWeight.w400 : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.applyStyleButton),
            ),
          ],
        ),
      ),
    );
  }
}
