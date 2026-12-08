import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/app/close_screen.dart';
import 'package:task_flow/core/logging/logging.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/data/attachments/file_kinds.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_flow.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Full-screen view of one attachment (ROADMAP 1.3.3): photos can be zoomed,
/// every file can be opened in another app, and the attachment can be
/// deleted (soft, with "Geri al"). A file that is gone from the device shows
/// a placeholder with "Yeniden ekle" (DESIGN §7).
class AttachmentViewerScreen extends ConsumerWidget {
  const new({required this.attachmentId, super.key});

  final String attachmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(attachmentByIdProvider(attachmentId));
    final attachment = async.value;
    final Widget body;
    if (async.isLoading) {
      body = const SizedBox.shrink();
    } else if (attachment == null) {
      body = EmptyState(title: l10n.attachmentNotFound);
    } else {
      body = _Body(attachment: attachment);
    }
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
                    semanticLabel: l10n.actionBack,
                    child: AppIcon(
                      AppIcons.chevronLeft,
                      color: tokens.colors.text,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      attachment?.fileName ?? l10n.attachmentViewerTitle,
                      style: tokens.typography.heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const new({required this.attachment});

  final Attachment attachment;

  Future<void> _open(BuildContext context, WidgetRef ref, File file) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    var opened = false;
    try {
      opened = await ref
          .read(externalOpenerProvider)
          .openFile(file.path, mime: attachment.mime);
    } on Object catch (error, stack) {
      ref
          .read(appLoggerProvider)
          .error(
            'attachments',
            'Opening ${attachment.id} failed',
            error: error,
            stackTrace: stack,
          );
    }
    if (!opened) {
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.attachmentOpenFailed)),
      );
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(attachmentRepositoryProvider);
    final undo = ref.read(undoSnackbarServiceProvider);
    await repo.delete(attachment.id);
    if (context.mounted) context.closeScreen();
    unawaited(
      undo.show(
        l10n.attachmentDeleted,
        onUndo: () => repo.restore(attachment.id),
      ),
    );
  }

  Future<void> _reattach(BuildContext context, WidgetRef ref) async {
    final added = await addAttachmentsFlow(
      context,
      ref,
      ownerType: attachment.ownerType,
      ownerId: attachment.ownerId,
      source: AttachmentSource.files,
    );
    if (added == 0) return;
    await ref.read(attachmentRepositoryProvider).delete(attachment.id);
    if (context.mounted) context.closeScreen();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final fileAsync = ref.watch(attachmentFileProvider(attachment));
    if (fileAsync.isLoading) return const SizedBox.shrink();
    final file = fileAsync.value;
    final actions = Padding(
      padding: EdgeInsets.all(tokens.space.pageGutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (file != null) ...[
            AppButton(
              label: l10n.attachmentOpenExternal,
              kind: ButtonKind.secondary,
              onPressed: () => unawaited(_open(context, ref, file)),
            ),
            SizedBox(height: tokens.space.xs),
          ],
          AppButton(
            label: l10n.attachmentDelete,
            kind: ButtonKind.danger,
            onPressed: () => unawaited(_delete(context, ref)),
          ),
        ],
      ),
    );
    final Widget content;
    if (file == null) {
      content = EmptyState(
        title: l10n.attachmentMissingTitle,
        message: l10n.attachmentMissingHint,
        action: AppButton(
          label: l10n.attachmentReattach,
          onPressed: () => unawaited(_reattach(context, ref)),
        ),
      );
    } else if (attachment.kind == AttachmentKind.image &&
        isDrawableImage(attachment.mime)) {
      content = InteractiveViewer(
        maxScale: 6,
        child: Center(
          child: Image.file(
            file,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) =>
                _FileFace(attachment: attachment),
          ),
        ),
      );
    } else {
      content = _FileFace(attachment: attachment);
    }
    return Column(
      children: [
        Expanded(child: content),
        actions,
      ],
    );
  }
}

class _FileFace extends StatelessWidget {
  const new({required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            AppIcons.document,
            size: 56,
            color: tokens.colors.textSecondary,
          ),
          SizedBox(height: tokens.space.sm),
          Text(attachment.fileName, style: tokens.typography.bodyStrong),
          SizedBox(height: tokens.space.xxs),
          Text(
            formatBytes(attachment.sizeBytes),
            style: tokens.typography.caption,
          ),
        ],
      ),
    );
  }
}
