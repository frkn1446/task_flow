import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/shell/app_tab.dart';
import 'package:task_flow/core/platform/device_class.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Navigation shell (DESIGN §2): the themed tab bar on phones, the side rail
/// from 600 dp on (tablet and desktop), and the floating "+" on the tabs
/// that offer quick add (it opens a placeholder sheet for now).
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

  /// Stand-in until the real quick-add sheet exists (ROADMAP 1.4).
  Future<void> _showQuickAddPlaceholder(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showAppBottomSheet<void>(
      context,
      title: l10n.quickAddTitle,
      builder: (context) =>
          Text(l10n.quickAddComingSoon, style: context.tokens.typography.meta),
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
                onAdd ?? () => unawaited(_showQuickAddPlaceholder(context)),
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
            Expanded(child: navigationShell),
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
