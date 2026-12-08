import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/shell/app_tab.dart';

/// Closing a full-screen page ("Kapat").
extension CloseScreen on BuildContext {
  /// Goes back one page; when the page is the only one on the stack (it
  /// came from a `taskflow://` link: a notification, a widget, a tile) it
  /// goes to Bugün instead. A plain `pop` would throw "There is nothing to
  /// pop" and leave the person on the page (DNT-33, found by the monkey).
  void closeScreen() {
    if (canPop()) {
      pop();
    } else {
      go(AppTab.today.path);
    }
  }
}
