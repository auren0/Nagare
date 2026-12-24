import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/local_image.dart';
import '../../../core/models/library_item.dart';
import '../../../core/models/media.dart';
import '../../../engine/platform_actions.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/providers.dart';
import '../../player/open_media.dart';

/// A downloaded picture or GIF with zoom; arrows go through the other ones.
class ImageScreen extends ConsumerStatefulWidget {
  const ImageScreen({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<ImageScreen> createState() => _ImageScreenState();
}

class _ImageScreenState extends ConsumerState<ImageScreen> {
  late var _id = widget.itemId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final library = ref.watch(libraryProvider).value;
    final images = <LibraryItem>[
      for (final item in library ?? const <LibraryItem>[])
        if (item.kind == MediaKind.image) item,
    ];
    final index = images.indexWhere((item) => item.id == _id);
    if (index < 0) {
      return Scaffold(
        appBar: AppBar(title: Text(library == null ? '' : l10n.notFound)),
      );
    }
    final item = images[index];
    final path = item.path;
    final actions = ref.watch(platformActionsProvider);
    void show(int i) {
      if (i >= 0 && i < images.length) setState(() => _id = images[i].id);
    }

    final missing = Center(child: Text(l10n.fileMissing));
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            show(index - 1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            show(index + 1),
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              if (actions != null && path != null)
                IconButton(
                  tooltip: l10n.openFile,
                  icon: const Icon(FluentIcons.open_24_regular),
                  onPressed: () => openExternally(context, actions, path),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: path == null
              ? missing
              : InteractiveViewer(
                  // A new picture starts unzoomed.
                  key: ValueKey(item.id),
                  maxScale: 8,
                  child: SizedBox.expand(
                    child: Image(
                      image: localImage(ref, path),
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => missing,
                    ),
                  ),
                ),
          bottomNavigationBar: images.length < 2
              ? null
              : SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: l10n.previous,
                        icon: const Icon(FluentIcons.chevron_left_24_regular),
                        onPressed: index == 0 ? null : () => show(index - 1),
                      ),
                      Text('${index + 1} / ${images.length}'),
                      IconButton(
                        tooltip: l10n.next,
                        icon: const Icon(FluentIcons.chevron_right_24_regular),
                        onPressed: index == images.length - 1
                            ? null
                            : () => show(index + 1),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
