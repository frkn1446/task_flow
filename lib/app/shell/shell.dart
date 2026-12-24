import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/shell/app_tab.dart';
import 'package:task_flow/core/platform/device_class.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/jobs/domain/job_draft.dart';
import 'package:task_flow/features/jobs/presentation/job_add_sheet.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Navigation shell (DESIGN §2): the themed tab bar on phones, the side rail
/// from 600 dp on (tablet and desktop), and the floating "+" on the tabs
/// where a job can be added (on Rutinler it starts with "Tekrarla").
class AppShell extends StatelessWidget {
  const new({required this.navigationShell, this.onAdd, super.key});

  final StatefulNavigationShell navigationShell;

  /// Called when the floating "+" is pressed.
  final VoidCallback? onAdd;

  void _select(int index) {
    // Tapping the active tab again returns to its root.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final tab = AppTab.values[navigationShell.currentIndex];
    final wide = MediaQuery.sizeOf(context).width >= tabletShortestSideDp;
    final items = [
      for (final t in AppTab.values)
        AppTabItem(icon: t.icon, label: t.label(l10n)),
    ];

    final addButton = tab.showsAddButton
        ? AddFab(
            onPressed:
                onAdd ??
                () => unawaited(
                  showJobAddSheet(
                    context,
                    when: tab == AppTab.routines
                        ? JobWhen.repeat
                        : JobWhen.today,
                  ),
                ),
            label: l10n.addButtonLabel,
          )
        : null;

    if (wide) {
      return Scaffold(
        backgroundColor: tokens.colors.background,
        floatingActionButton: addButton,
        body: Row(
          children: [
            AppNavRail(
              items: items,
              selectedIndex: navigationShell.currentIndex,
              onSelected: _select,
            ),
            // The rail already keeps clear of a cutout on its side.
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                child: navigationShell,
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: tokens.colors.background,
      floatingActionButton: addButton,
      body: navigationShell,
      bottomNavigationBar: AppTabBar(
        items: items,
        selectedIndex: navigationShell.currentIndex,
        onSelected: _select,
      ),
    );
  }
}
