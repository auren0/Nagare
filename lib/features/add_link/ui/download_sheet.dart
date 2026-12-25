import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/setup_banner.dart';
import '../../../core/models/media.dart';
import '../../../core/utils/source_name.dart';
import '../../../engine/download_engine.dart';
import '../../../engine/engine_provider.dart';
import '../../settings/providers.dart';
import '../enqueue.dart';
import '../providers.dart';
import 'configure_step.dart';
import 'custom_step.dart';
import 'file_step.dart';
import 'found_step.dart';
import 'playlist_step.dart';

/// True if something was added to the queue.
Future<bool> showDownloadSheet(BuildContext context, String url) async {
  final added = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => DownloadSheet(url: url),
  );
  return added ?? false;
}

class DownloadSheet extends ConsumerStatefulWidget {
  const DownloadSheet({super.key, required this.url});

  final String url;

  @override
  ConsumerState<DownloadSheet> createState() => _DownloadSheetState();
}

class _DownloadSheetState extends ConsumerState<DownloadSheet> {
  var _kind = MediaKind.video;
  var _custom = false;
  late int? _height = ref.read(preferredHeightProvider);

  /// Set when the user still has something to choose or confirm.
  ProbeResult? _review;

  Future<void> _start() async {
    await ref.read(probeProvider.notifier).probe(widget.url, kind: _kind);
    // Also not while the sheet is on its way out.
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    final result = ref.read(probeProvider).value;
    if (result == null) return;
    // Pictures have nothing to choose. A file is always shown first: its
    // name, type and size.
    if ((_custom && result is MediaInfo) ||
        result is PlaylistInfo ||
        result is FileInfo ||
        result is PageMedia) {
      setState(() => _review = result);
      return;
    }
    enqueue(ref, result, kind: _kind, maxHeight: _height);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final probe = ref.watch(probeProvider);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 +
            MediaQuery.paddingOf(context).bottom +
            MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: switch (_review) {
        final PlaylistInfo playlist => PlaylistStep(
          playlist: playlist,
          kind: _kind,
          height: _custom ? null : _height,
        ),
        final FileInfo file => FileStep(file: file),
        final PageMedia page => FoundStep(
          page: page,
          kind: _kind,
          height: _custom ? null : _height,
        ),
        final result? => CustomStep(
          result: result,
          kind: _kind,
          height: _custom ? null : _height,
        ),
        null => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SetupBanner(),
            ValueListenableBuilder(
              valueListenable: ref.watch(probeProvider.notifier).steps,
              builder: (context, steps, _) => ConfigureStep(
                source: sourceName(widget.url),
                imagesHint:
                    ref.watch(imageEngineProvider) != null &&
                    !ref.watch(imagesProvider) &&
                    switch (probe.error) {
                      EngineException(:final message) => message.contains(
                        'No video',
                      ),
                      _ => false,
                    },
                steps: steps,
                kind: _kind,
                custom: _custom,
                height: _height,
                probe: probe,
                onKind: (kind) => setState(() => _kind = kind),
                onCustom: (custom) => setState(() => _custom = custom),
                onHeight: (height) => setState(() => _height = height),
                onStart: _start,
              ),
            ),
          ],
        ),
      },
    );
  }
}
