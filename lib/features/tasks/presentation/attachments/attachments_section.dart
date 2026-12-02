import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_flow/core/theme/tokens/theme_tokens.dart';
import 'package:task_flow/core/widgets/widgets.dart';
import 'package:task_flow/features/tasks/data/attachments/file_kinds.dart';
import 'package:task_flow/features/tasks/domain/attachment.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_flow.dart';
import 'package:task_flow/features/tasks/presentation/attachments/attachment_providers.dart';
import 'package:task_flow/l10n/generated/app_localizations.dart';

/// Where the viewer page of [attachmentId] is.
String attachmentLocation(String attachmentId) => '/attachment/$attachmentId';

/// The thumbnails of one owner's attachments plus the "Ek ekle" button
/// (ROADMAP 1.3.3, 1.3.4). Photos show as pictures, other files as a tile
/// with the file name; a tap opens the viewer page.
class AttachmentsSection extends ConsumerWidget {
  const new({required this.ownerType, required this.ownerId, super.key});

  final AttachmentOwnerType ownerType;
  final String ownerId;

  static const _cell = 88.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final items =
        ref.watch(attachmentsOfProvider(ownerType, ownerId)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (items.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space.xs),
            child: Wrap(
              spacing: tokens.space.xs,
              runSpacing: tokens.space.xs,
              children: [
                for (final item in items)
                  AttachmentTile(
                    key: ValueKey('attachment:${item.id}'),
                    attachment: item,
                    size: _cell,
                    onTap: () =>
                        unawaited(context.push(attachmentLocation(item.id))),
                  ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: l10n.attachmentAdd,
            kind: ButtonKind.soft,
            small: true,
            icon: AppIcons.add,
            onPressed: () => unawaited(
              addAttachmentsFlow(
                context,
                ref,
                ownerType: ownerType,
                ownerId: ownerId,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// One square thumbnail: the photo itself, or a file tile with the name.
class AttachmentTile extends ConsumerWidget {
  const new({
    required this.attachment,
    required this.size,
    required this.onTap,
    super.key,
  });

  final Attachment attachment;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final l10n = AppLocalizations.of(context);
    final file = ref.watch(attachmentFileProvider(attachment)).value;
    final radius = BorderRadius.circular(tokens.radii.card - 8);
    final face = _fileFace(context);
    final picture =
        attachment.kind == AttachmentKind.image &&
        isDrawableImage(attachment.mime) &&
        file != null;
    return Tappable(
      onTap: onTap,
      semanticLabel: l10n.attachmentTileLabel(attachment.fileName),
      minSize: size,
      child: ClipRRect(
        borderRadius: radius,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: tokens.colors.surfaceMuted,
            border: Border.all(color: tokens.colors.divider),
            borderRadius: radius,
          ),
          child: picture ? _Thumbnail(file: file, fallback: face) : face,
        ),
      ),
    );
  }

  Widget _fileFace(BuildContext context) {
    final tokens = context.tokens;
    final ext = extensionOf(attachment.fileName);
    return Padding(
      padding: EdgeInsets.all(tokens.space.xs),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(
            AppIcons.document,
            size: 22,
            color: tokens.colors.textSecondary,
          ),
          if (ext.isNotEmpty)
            Text(ext.toUpperCase(), style: tokens.typography.caption),
          Text(
            attachment.fileName,
            style: tokens.typography.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const new({required this.file, required this.fallback});

  final File file;
  final Widget fallback;

  @override
  Widget build(BuildContext context) => Image.file(
    file,
    fit: BoxFit.cover,
    cacheWidth: 256,
    errorBuilder: (context, error, stack) => fallback,
  );
}
