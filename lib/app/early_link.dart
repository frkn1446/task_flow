import 'package:flutter/widgets.dart';

/// Keeps a link that arrives while the app is still starting.
///
/// When Android ended the process but kept the task, a tap on a widget or a
/// notification recreates the activity with its *old* start link and hands
/// the new one over right afterwards. At that moment the database is being
/// opened and no router listens yet: the link was lost and the app opened on
/// Bugün (DNT-34 G). This listens from the first line of the start until the
/// router is on screen.
class EarlyLink with WidgetsBindingObserver {
  new() {
    WidgetsBinding.instance.addObserver(this);
  }

  Uri? _uri;

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async {
    _uri = routeInformation.uri;
    return true;
  }

  /// The link that came meanwhile, if any. From here on the router listens.
  Uri? take() {
    WidgetsBinding.instance.removeObserver(this);
    final uri = _uri;
    _uri = null;
    return uri;
  }
}
