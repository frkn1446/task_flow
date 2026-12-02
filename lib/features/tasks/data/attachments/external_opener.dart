import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hands a file or a web address to another app (ROADMAP 1.3.3). Each call
/// says whether something took it; the caller decides what to do when not.
/// None of this needs the INTERNET permission: the other app does the work.
abstract interface class ExternalOpener {
  /// Opens the local file at [path] in an app that handles [mime].
  Future<bool> openFile(String path, {required String mime});

  /// Opens [uri] in the browser.
  Future<bool> openUrl(Uri uri);
}

/// Real implementation over `open_filex` and `url_launcher`.
class SystemExternalOpener implements ExternalOpener {
  const new();

  @override
  Future<bool> openFile(String path, {required String mime}) async {
    final result = await OpenFilex.open(path, type: mime);
    return result.type == ResultType.done;
  }

  @override
  Future<bool> openUrl(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);
}
