import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/clock/today_provider.dart';
import 'package:task_flow/core/engines/gamification/gamification.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/gamification/data/gamification_repository.dart';
import 'package:task_flow/features/gamification/presentation/badge_labels.dart';
import 'package:task_flow/features/gamification/presentation/gamification_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the achievements screen.
const achievementsLocation = '/achievements';

/// "Başarılar" (ROADMAP 3.5.3–3.5.5): badges (light and up), level and XP
/// bar (medium and up), points and the reward shop (heavy).
class AchievementsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final level = ref.watch(gamificationLevelProvider);
    final earned = ref.watch(earnedBadgeCodesProvider).value ?? const {};
    final xp = levelProgress(ref.watch(totalXpProvider));
    final gutter = tokens.space.pageGutter;
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(gutter, 0, gutter, tokens.space.xxl),
          children: [
            Row(
              children: [
                Tappable(
                  onTap: context.closeScreen,
                  semanticLabel: l10n.runClose,
                  minSize: 44,
                  child: AppIcon(AppIcons.close, color: tokens.colors.text),
                ),
                Expanded(
                  child: Text(
                    l10n.achievementsTitle,
                    style: tokens.typography.heading,
                  ),
                ),
              ],
            ),
            if (level == GamificationLevel.off)
              Padding(
                padding: EdgeInsets.only(top: tokens.space.md),
                child: Text(
                  l10n.achievementsOff,
                  key: const ValueKey('achievements-off'),
                  style: tokens.typography.meta,
                ),
              ),
            if (level.xp) ...[
              SizedBox(height: tokens.space.sm),
              Text(
                l10n.achievementsLevel('${xp.level}'),
                key: const ValueKey('achievements-level'),
                style: tokens.typography.heading,
              ),
              SizedBox(height: tokens.space.xxs),
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: tokens.colors.divider,
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: xp.fraction.clamp(0, 1).toDouble(),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.colors.accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const SizedBox(height: 8),
                  ),
                ),
              ),
              Text(
                l10n.achievementsXp('${xp.into}', '${xp.span}'),
                style: tokens.typography.caption,
              ),
            ],
            if (level.badges) ...[
              SectionHeader(l10n.achievementsBadges),
              for (final b in BadgeCode.values)
                _BadgeRow(
                  name: badgeName(l10n, b.code),
                  hint: earned.contains(b.code)
                      ? badgeHint(l10n, b.code)
                      : l10n.achievementsLocked,
                  earned: earned.contains(b.code),
                  badgeKey: ValueKey('badge-${b.code}'),
                ),
            ],
            if (level.shop) const _Shop(),
          ],
        ),
      ),
    );
  }
}

class _BadgeRow extends StatelessWidget {
  const new({
    required this.name,
    required this.hint,
    required this.earned,
    required this.badgeKey,
  });

  final String name;
  final String hint;
  final bool earned;
  final Key badgeKey;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      key: badgeKey,
      padding: EdgeInsets.symmetric(vertical: tokens.space.xxs),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: earned ? tokens.colors.accent : tokens.colors.divider,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AppIcon(
                earned ? AppIcons.check : AppIcons.sparkle,
                size: 18,
                color: earned
                    ? tokens.colors.onAccent
                    : tokens.colors.textFaint,
              ),
            ),
          ),
          SizedBox(width: tokens.space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: earned
                      ? tokens.typography.bodyStrong
                      : tokens.typography.body.copyWith(
                          color: tokens.colors.textFaint,
                        ),
                ),
                Text(hint, style: tokens.typography.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Shop extends ConsumerWidget {
  const new();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final result = await showAppBottomSheet<({String title, int cost})>(
      context,
      title: l10n.achievementsAddReward,
      builder: (sheet) => const _RewardSheet(),
    );
    if (result == null) return;
    await ref
        .read(gamificationRepositoryProvider)
        .addReward(title: result.title, cost: result.cost);
  }

  Future<void> _buy(WidgetRef ref, AppLocalizations l10n, Reward r) async {
    final ok = await ref
        .read(gamificationRepositoryProvider)
        .redeem(r, ref.read(todayProvider));
    unawaited(
      ref
          .read(undoSnackbarServiceProvider)
          .show(ok ? l10n.achievementsBought(r.title) : l10n.achievementsShort),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final rewards = ref.watch(rewardsProvider).value ?? const <Reward>[];
    final points = ref.watch(pointsBalanceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l10n.achievementsShop),
        Text(
          l10n.achievementsPoints('$points'),
          key: const ValueKey('achievements-points'),
          style: tokens.typography.heading,
        ),
        if (rewards.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.space.xs),
            child: Text(
              l10n.achievementsShopEmpty,
              style: tokens.typography.meta,
            ),
          ),
        for (final r in rewards)
          Padding(
            key: ValueKey('reward-${r.id}'),
            padding: EdgeInsets.symmetric(vertical: tokens.space.xxs),
            child: Row(
              children: [
                Expanded(child: Text(r.title, style: tokens.typography.body)),
                AppButton(
                  label: l10n.achievementsBuy('${r.cost}'),
                  small: true,
                  kind: ButtonKind.soft,
                  onPressed: () => unawaited(_buy(ref, l10n, r)),
                ),
                SizedBox(width: tokens.space.xs),
                Tappable(
                  onTap: () => unawaited(
                    ref.read(gamificationRepositoryProvider).removeReward(r.id),
                  ),
                  semanticLabel: l10n.achievementsRemoveReward,
                  minSize: 36,
                  child: AppIcon(
                    AppIcons.close,
                    size: 14,
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: tokens.space.xs),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.achievementsAddReward,
            small: true,
            kind: ButtonKind.soft,
            onPressed: () => unawaited(_add(context, ref)),
          ),
        ),
      ],
    );
  }
}

class _RewardSheet extends StatefulWidget {
  const new();

  @override
  State<_RewardSheet> createState() => _RewardSheetState();
}

class _RewardSheetState extends State<_RewardSheet> {
  final _title = TextEditingController();
  final _cost = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _cost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.space.pageGutter,
        0,
        tokens.space.pageGutter,
        tokens.space.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            controller: _title,
            label: l10n.achievementsRewardTitle,
            autofocus: true,
          ),
          SizedBox(height: tokens.space.xs),
          AppTextField(
            controller: _cost,
            label: l10n.achievementsRewardCost,
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: tokens.space.sm),
          AppButton(
            label: l10n.achievementsAddReward,
            expand: true,
            onPressed: () {
              final cost = int.tryParse(_cost.text.trim());
              if (_title.text.trim().isEmpty || cost == null || cost <= 0) {
                return;
              }
              Navigator.of(context).pop((title: _title.text, cost: cost));
            },
          ),
        ],
      ),
    );
  }
}
