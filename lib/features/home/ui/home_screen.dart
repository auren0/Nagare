import 'dart:async';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../app/widgets/empty_state.dart';
import '../../../app/widgets/item_transitions.dart';
import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/optional_scrollbar.dart';
import '../../../app/widgets/setup_banner.dart';
import '../../../app/widgets/source_logo.dart';
import '../../../app/widgets/toast.dart';
import '../../../core/utils/source_name.dart';
import '../../../l10n/app_localizations.dart';
import '../../add_link/providers.dart';
import '../../add_link/ui/download_sheet.dart';
import '../../../core/models/download.dart';
import '../../queue/providers.dart';
import '../../queue/ui/playlist_group.dart';
import '../../queue/ui/task_grid.dart';
import 'home_header.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _controller = TextEditingController();
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(sharedLinkProvider, (_, link) {
      if (link == null) return;
      // After the frame: the navigator cannot be changed while it builds.
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _openShared(link))
        ..ensureVisualUpdate();
    }, fireImmediately: true);
  }

  void _openShared(String link) {
    if (!mounted) return;
    ref.read(sharedLinkProvider.notifier).clear();
    // Back to this screen from settings, the list or an earlier sheet.
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    Navigator.of(context).popUntil((r) => r.isFirst);
    _controller.text = link;
    unawaited(_open());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text?.trim() ?? '';
    final link = extractLink(text);
    if (link == null) {
      final l10n = AppLocalizations.of(context);
      showToast(
        ScaffoldMessenger.of(context),
        text.isEmpty ? l10n.clipboardEmpty : l10n.noLinkInClipboard,
        icon: FluentIcons.clipboard_error_24_regular,
      );
      return;
    }
    _controller.text = link;
    setState(() => _invalid = false);
  }

  Future<void> _open() async {
    final url = _controller.text.trim();
    setState(() => _invalid = !isWebLink(url));
    if (_invalid) return;
    FocusScope.of(context).unfocus();
    final added = await showDownloadSheet(context, url);
    if (added && mounted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(queueProvider).reversed.toList();
    // Newest playlist first, like the cards.
    final playlists = <String, List<DownloadTask>>{};
    for (final task in tasks) {
      if (task.request.playlistId case final id?) {
        (playlists[id] ??= []).add(task);
      }
    }
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 64,
        leading: IconButton(
          tooltip: l10n.settings,
          icon: const Icon(FluentIcons.settings_24_regular),
          onPressed: () => context.push('/settings'),
        ),
        actions: [
          IconButton(
            tooltip: l10n.downloads,
            icon: const Icon(FluentIcons.video_clip_multiple_24_regular),
            onPressed: () => context.push('/downloads'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: OptionalScrollbar(
            builder: (scroll) => ListView(
              controller: scroll,
              // The bottom space keeps the last card clear of the buttons.
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 176),
              children: [
                const HomeHeader(),
                const SizedBox(height: 8),
                ValueListenableBuilder(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    final source = sourceName(value.text.trim());
                    return TextField(
                      controller: _controller,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      onSubmitted: (_) => _open(),
                      decoration: InputDecoration(
                        labelText: l10n.videoLink,
                        errorText: _invalid ? l10n.invalidLink : null,
                        errorMaxLines: 2,
                        prefixIcon: sourceBrands.containsKey(source)
                            ? Center(widthFactor: 1, child: SourceLogo(source!))
                            : const Icon(FluentIcons.link_24_regular),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const SetupBanner(),
                // Both stay when empty, so that the last one can leave.
                AnimatedItems(
                  items: playlists.entries.toList(),
                  id: (playlist) => playlist.key,
                  builder: (context, entries, list) => Column(
                    children: [
                      for (final entry in entries)
                        list.row(
                          entry,
                          PlaylistGroup(
                            tasks: entry.item.value.reversed.toList(),
                          ),
                        ),
                    ],
                  ),
                ),
                TaskGrid(
                  tasks: [
                    for (final task in tasks)
                      if (task.request.playlistId == null) task,
                  ],
                ),
                if (tasks.isEmpty)
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: motion(context),
                    builder: (context, value, child) =>
                        Opacity(opacity: value, child: child),
                    child: EmptyState(
                      icon: FluentIcons.arrow_download_24_regular,
                      text: l10n.homeHint,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton(
              heroTag: 'paste',
              tooltip: l10n.paste,
              onPressed: _paste,
              child: const Icon(FluentIcons.clipboard_paste_24_regular),
            ),
            const SizedBox(height: 24),
            FloatingActionButton(
              heroTag: 'download',
              tooltip: l10n.download,
              onPressed: _open,
              child: const Icon(FluentIcons.arrow_download_24_regular),
            ),
          ],
        ),
      ),
    );
  }
}
