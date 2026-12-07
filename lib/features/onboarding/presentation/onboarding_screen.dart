import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/db/app_meta_store.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/onboarding/presentation/onboarding_providers.dart';
import 'package:task_flow/features/planning/presentation/notification_permission.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Location of the introduction.
const onboardingLocation = '/onboarding';

/// The three-screen introduction of the first start (DESIGN §3.13,
/// ROADMAP 1.10.1). The last screen starts the app with or without sample
/// data.
class OnboardingScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _page = 0;

  Future<void> _finish({required bool samples}) async {
    final meta = ref.read(appMetaStoreProvider);
    if (samples) {
      await ref.read(sampleDataServiceProvider).add();
      ref.invalidate(sampleDataExistsProvider);
    }
    await meta.set(AppMetaKeys.onboardingDone, '1');
    if (mounted) context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final pages = [
      (l10n.onbTitle1, l10n.onbBody1, AppIcons.today),
      (l10n.onbTitle2, l10n.onbBody2, AppIcons.play),
      (l10n.onbTitle3, l10n.onbBody3, AppIcons.check),
    ];
    final (title, body, icon) = pages[_page];
    final last = _page == pages.length - 1;
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(tokens.space.pageGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: last
                    ? const SizedBox(height: 40)
                    : AppButton(
                        label: l10n.onbSkip,
                        small: true,
                        kind: ButtonKind.soft,
                        onPressed: () =>
                            setState(() => _page = pages.length - 1),
                      ),
              ),
              // Scrolls when a big text size leaves too little room.
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppIcon(
                            icon,
                            size: 56,
                            color: tokens.colors.accentGraphic,
                          ),
                          SizedBox(height: tokens.space.lg),
                          Text(title, style: tokens.typography.display),
                          SizedBox(height: tokens.space.sm),
                          Text(body, style: tokens.typography.body),
                          if (last) const OnboardingPermission(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: EdgeInsets.all(tokens.space.xxs),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page
                            ? tokens.colors.accentGraphic
                            : tokens.colors.budgetFree,
                      ),
                    ),
                ],
              ),
              SizedBox(height: tokens.space.md),
              if (last) ...[
                AppButton(
                  label: l10n.onbStartSamples,
                  expand: true,
                  onPressed: () => unawaited(_finish(samples: true)),
                ),
                SizedBox(height: tokens.space.xs),
                AppButton(
                  label: l10n.onbStartEmpty,
                  expand: true,
                  kind: ButtonKind.soft,
                  onPressed: () => unawaited(_finish(samples: false)),
                ),
              ] else
                AppButton(
                  label: l10n.onbNext,
                  expand: true,
                  onPressed: () => setState(() => _page++),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
