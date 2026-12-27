import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Opens a modal bottom sheet in the app's style: rounded top corners, a
/// drag handle, an optional [title] and scrollable [builder] content that is
/// pushed up by the keyboard. Resolves with the value passed to
/// `Navigator.pop`.
Future<T?> showAppBottomSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
}) {
  final tokens = context.tokens;
  return showModalBottomSheet<T>(
    context: context,
    // The root navigator puts the sheet above the add button and the tab
    // bar of the shell; in a tab's own navigator they stayed on top of it
    // and took the taps at the bottom right.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: false,
    backgroundColor: tokens.colors.surface,
    barrierColor: tokens.colors.scrim,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(tokens.radii.sheet),
      ),
    ),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      maxWidth: 640,
    ),
    clipBehavior: Clip.antiAlias,
    // The colour of the route is fixed when it opens; this one follows when
    // the system goes dark while the sheet is open (DNT-35).
    builder: (context) => Material(
      color: context.tokens.colors.surface,
      child: AppBottomSheetScaffold(title: title, child: builder(context)),
    ),
  );
}

/// The inside of a sheet: handle, title and padded, scrollable content.
class AppBottomSheetScaffold extends StatelessWidget {
  const new({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: tokens.motion.fast,
      curve: tokens.motion.curve,
      padding: EdgeInsets.only(bottom: keyboard),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: AppLocalizations.of(context).sheetHandleLabel,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.space.sm),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.colors.checkboxBorder,
                    borderRadius: tokens.radii.pillRadius,
                  ),
                ),
              ),
            ),
          ),
          if (title != null)
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.space.pageGutter,
                0,
                tokens.space.pageGutter,
                tokens.space.sm,
              ),
              child: Text(title!, style: tokens.typography.heading),
            ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                tokens.space.pageGutter,
                0,
                tokens.space.pageGutter,
                // The system navigation bar, unless the keyboard covers it.
                tokens.space.xl + MediaQuery.paddingOf(context).bottom,
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
