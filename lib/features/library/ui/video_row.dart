import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../app/widgets/media_text.dart';
import '../../../app/widgets/menu_item.dart';
import '../../../app/widgets/source_logo.dart';
import '../../../app/widgets/thumbnail.dart';
import '../../../core/models/library_item.dart';
import '../../../core/utils/file_name.dart';
import '../../../core/utils/format.dart';
import '../../player/open_media.dart';
import '../../../engine/platform_actions.dart';
import '../../../l10n/app_localizations.dart';
import 'delete_dialog.dart';
import 'rename_dialog.dart';

/// A downloaded file: preview, title with details and its size on the right.
class VideoRow extends ConsumerWidget {
  const VideoRow({
    super.key,
    required this.item,
    required this.onSelect,
    this.selected,
    this.missing = false,
  });

  /// The file is gone.
  final bool missing;

  final LibraryItem item;

  /// Null outside of the selection mode.
  final bool? selected;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final actions = ref.watch(platformActionsProvider);
    final by = joinFacts([item.source, item.uploader]);
    final facts = joinFacts([
      if (item.duration case final duration?) formatDuration(duration),
      formatQuality(item.resolution, item.format),
    ]);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final canOpen = actions != null && item.path != null && !missing;
    final risky = isRiskyExtension(item.format);
    final selecting = selected != null;
    final checked = selected ?? false;
    final duration = motion(context);
    final thumbnail = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 80,
        height: 45,
        child: Opacity(
          opacity: missing ? 0.4 : 1,
          child: Thumbnail(
            url: item.thumbnailUrl,
            kind: item.kind,
            path: item.path,
            format: item.format,
          ),
        ),
      ),
    );
    final highlight = theme.colorScheme.secondaryContainer;
    Widget tile(Color? color) => ListTile(
      contentPadding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
      selected: checked,
      tileColor: color,
      selectedTileColor: color,
      horizontalTitleGap: 12,
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The box comes out of the edge and pushes the picture along.
          _Reveal(
            open: selecting,
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: AnimatedSwitcher(
                duration: duration,
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Icon(
                  checked
                      ? FluentIcons.checkbox_checked_24_filled
                      : FluentIcons.checkbox_unchecked_24_regular,
                  key: ValueKey(checked),
                  color: checked ? theme.colorScheme.primary : null,
                ),
              ),
            ),
          ),
          thumbnail,
        ],
      ),
      // One height, so that all rows are equal.
      title: MediaText(
        title: item.title,
        author: by.isEmpty
            ? null
            : SourceText(item.source, by, style: muted, maxLines: 1),
        source: missing
            ? Row(
                children: [
                  Icon(
                    FluentIcons.warning_16_regular,
                    size: 14,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.fileMissing,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
                ],
              )
            : Text(
                facts,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
        sourceStyle: muted,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.sizeBytes case final size?)
            Text(formatSize(l10n, size), style: theme.textTheme.labelLarge),
          const SizedBox(width: 8),
          _Reveal(
            open: !selecting,
            alignment: AlignmentDirectional.centerEnd,
            child: AppMenuButton<void>(
              tooltip: l10n.more,
              icon: const Icon(FluentIcons.more_vertical_20_regular),
              itemBuilder: (_) => [
                if (canOpen)
                  iconMenuItem(
                    // A program is never run from here, and the menu says why.
                    risky
                        ? FluentIcons.warning_20_regular
                        : FluentIcons.open_20_regular,
                    risky ? l10n.riskyMenu : l10n.openFile,
                    onTap: () => openExternally(
                      context,
                      actions,
                      item.path!,
                      format: item.format,
                    ),
                  ),
                iconMenuItem(
                  FluentIcons.rename_20_regular,
                  l10n.rename,
                  onTap: () => renameItem(context, ref, item),
                ),
                iconMenuItem(
                  FluentIcons.select_all_on_20_regular,
                  l10n.select,
                  onTap: onSelect,
                ),
                iconMenuItem(
                  FluentIcons.delete_20_regular,
                  l10n.delete,
                  onTap: () =>
                      confirmDelete(context, ref, {item.id}, title: item.title),
                ),
              ],
            ),
          ),
        ],
      ),
      onLongPress: onSelect,
      onTap: selecting
          ? onSelect
          : () => openMedia(
              context,
              ref,
              id: item.id,
              kind: item.kind,
              path: item.path,
              format: item.format,
            ),
    );
    return TweenAnimationBuilder(
      tween: ColorTween(
        end: checked
            ? highlight.withValues(alpha: 0.5)
            : highlight.withValues(alpha: 0),
      ),
      duration: duration,
      builder: (context, color, _) => tile(color),
    );
  }
}

/// Grows from nothing to the width of [child] and back.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.open,
    required this.alignment,
    required this.child,
  });

  final bool open;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: open ? 1 : 0),
    duration: motion(context),
    curve: Curves.easeInOutCubic,
    builder: (context, value, _) => value == 0
        ? const SizedBox.shrink()
        : ClipRect(
            child: Align(
              alignment: alignment,
              widthFactor: value,
              heightFactor: 1,
              child: IgnorePointer(
                ignoring: !open,
                child: Opacity(opacity: value, child: child),
              ),
            ),
          ),
  );
}
