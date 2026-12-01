import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'undo_snackbar.g.dart';

/// How long the "Geri al" bar stays (DECISIONS D3: 4 seconds).
const undoSnackbarDuration = Duration(seconds: 4);

/// How an undo snackbar ended.
enum UndoOutcome {
  /// The user pressed "Geri al".
  undone,

  /// The bar timed out or was replaced; the change stays.
  dismissed,
}

/// Shows messages with a "Geri al" (undo) action from anywhere in the app.
///
/// One bar at a time: showing a new one replaces the previous one, which
/// ends as [UndoOutcome.dismissed] (the earlier change is final). The
/// service talks to the root `ScaffoldMessenger` through [messengerKey]
/// (wired in `TaskFlowApp`), so callers need no `BuildContext`. The
/// messenger sits above the theme, so styling and strings come from
/// [contextKey], a widget below the theme and localizations.
class UndoSnackbarService {
  new(this.messengerKey, this.contextKey);

  final GlobalKey<ScaffoldMessengerState> messengerKey;
  final GlobalKey contextKey;

  /// Shows [message] with an undo action. Completes when the bar is gone;
  /// [onUndo] runs first when the user pressed the action.
  Future<UndoOutcome> show(
    String message, {
    FutureOr<void> Function()? onUndo,
    Duration duration = undoSnackbarDuration,
  }) async {
    final messenger = messengerKey.currentState;
    final context = contextKey.currentContext;
    if (messenger == null || context == null) return UndoOutcome.dismissed;
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);

    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: tokens.typography.body.copyWith(color: tokens.colors.surface),
        ),
        duration: duration,
        persist: false,
        behavior: SnackBarBehavior.floating,
        backgroundColor: tokens.colors.text,
        elevation: 0,
        margin: EdgeInsets.all(tokens.space.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radii.control),
        ),
        action: onUndo == null
            ? null
            : SnackBarAction(
                label: l10n.actionUndo,
                textColor: tokens.colors.accentOptions.first,
                onPressed: () {},
              ),
      ),
    );
    final reason = await controller.closed;
    if (reason == SnackBarClosedReason.action) {
      await onUndo?.call();
      return UndoOutcome.undone;
    }
    return UndoOutcome.dismissed;
  }
}

/// Key of the root `ScaffoldMessenger`, shared by the app widget and the
/// undo service.
@Riverpod(keepAlive: true)
GlobalKey<ScaffoldMessengerState> rootMessengerKey(Ref ref) =>
    GlobalKey<ScaffoldMessengerState>(debugLabel: 'rootMessenger');

/// Key of a widget below the theme and localizations (see
/// [UndoSnackbarService]).
@Riverpod(keepAlive: true)
GlobalKey rootContextKey(Ref ref) => GlobalKey(debugLabel: 'rootContext');

@Riverpod(keepAlive: true)
UndoSnackbarService undoSnackbarService(Ref ref) => UndoSnackbarService(
  ref.watch(rootMessengerKeyProvider),
  ref.watch(rootContextKeyProvider),
);
