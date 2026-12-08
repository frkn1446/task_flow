import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/backup/presentation/backup_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

part 'logs_screen.g.dart';

/// Location of the error log viewer.
const logsLocation = '/logs';

/// How many of the newest lines the viewer shows.
const logLinesShown = 300;

/// The text of the newest log files, newest entries last (ROADMAP 1.11.5).
@riverpod
Future<String> logText(Ref ref) async {
  final dir = await ref.watch(logDirectoryProvider)();
  if (!dir.existsSync()) return '';
  final files = [
    for (final e in dir.listSync())
      if (e is File && e.path.endsWith('.log')) e,
  ]..sort((a, b) => a.path.compareTo(b.path));
  final buffer = StringBuffer();
  for (final f in files) {
    buffer.writeln(f.readAsStringSync());
  }
  return buffer.toString().trimRight();
}

/// The error log (DESIGN §3.13, ROADMAP 1.11.5): the latest lines and an
/// export of the whole log.
class LogsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final text = ref.watch(logTextProvider).value ?? '';
    final lines = const LineSplitter().convert(text);
    final shown = lines.length > logLinesShown
        ? lines.sublist(lines.length - logLinesShown)
        : lines;
    return Scaffold(
      backgroundColor: tokens.colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.space.xs,
                tokens.space.xs,
                tokens.space.pageGutter,
                tokens.space.xs,
              ),
              child: Row(
                children: [
                  Tappable(
                    onTap: context.closeScreen,
                    semanticLabel: l10n.runClose,
                    child: AppIcon(AppIcons.close, color: tokens.colors.text),
                  ),
                  Expanded(
                    child: Text(
                      l10n.logsTitle,
                      style: tokens.typography.heading,
                    ),
                  ),
                  if (text.isNotEmpty)
                    AppButton(
                      label: l10n.logsExport,
                      small: true,
                      kind: ButtonKind.soft,
                      onPressed: () => unawaited(() async {
                        final saved = await ref
                            .read(backupFilesProvider)
                            .save(
                              'task_flow_log.txt',
                              Uint8List.fromList(utf8.encode(text)),
                              mimeType: 'text/plain',
                            );
                        if (saved) {
                          unawaited(
                            ref
                                .read(undoSnackbarServiceProvider)
                                .show(l10n.logsExported),
                          );
                        }
                      }()),
                    ),
                ],
              ),
            ),
            Expanded(
              child: shown.isEmpty
                  ? EmptyState(title: l10n.logsEmpty)
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                        tokens.space.pageGutter,
                        0,
                        tokens.space.pageGutter,
                        tokens.space.xxl,
                      ),
                      children: [
                        for (final line in shown)
                          Text(line, style: tokens.typography.mono),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
