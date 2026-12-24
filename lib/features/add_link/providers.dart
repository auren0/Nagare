import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/media.dart';
import '../../core/utils/error_kind.dart';
import '../../core/utils/time_limit.dart';
import '../../core/utils/wikimedia.dart';
import '../../engine/download_engine.dart';
import '../../engine/engine_provider.dart';
import '../settings/providers.dart';

bool isWebLink(String text) {
  final uri = Uri.tryParse(text);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

/// The first web link in [text]; apps often share it inside a sentence.
String? extractLink(String text) {
  for (final match in RegExp(r'https?://[^\s<>"]+').allMatches(text)) {
    final link = match[0]!.replaceFirst(RegExp(r'[.,;:!?)\]]+$'), '');
    if (isWebLink(link)) return link;
  }
  return null;
}

/// A link sent to the app from outside, waiting to be opened. Empty if the
/// shared text had none.
class SharedLinkNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String link) => state = link;

  void clear() => state = null;
}

final sharedLinkProvider = NotifierProvider<SharedLinkNotifier, String?>(
  SharedLinkNotifier.new,
);

/// How long reading a link may take before it is given up.
const probeTimeout = Duration(seconds: 45);

/// Null data means nothing has been probed yet.
class ProbeNotifier extends Notifier<AsyncValue<ProbeResult?>> {
  /// Stops the programs of the read in progress.
  void Function()? _abandon;

  @override
  AsyncValue<ProbeResult?> build() {
    // The sheet was closed: nobody waits for the answer any more.
    ref.onDispose(() => _abandon?.call());
    return const AsyncData(null);
  }

  Future<void> probe(String link) async {
    final url = fixWikimediaLink(link);
    state = const AsyncLoading();
    final engine = ref.read(downloadEngineProvider);
    final images = ref.read(imagesProvider)
        ? ref.read(imageEngineProvider)
        : null;
    final setup = ref.read(engineSetupProvider);
    var abandoned = false;
    void abandon() {
      abandoned = true;
      unawaited(engine.cancelProbe().onError((_, _) {}));
      if (images != null) {
        unawaited(images.cancelProbe().onError((_, _) {}));
      }
    }

    Future<ProbeResult?> read() async {
      try {
        return await engine.probe(url);
      } on EngineException catch (e) {
        if (images == null || abandoned) rethrow;
        // yt-dlp found no video; there may be pictures.
        try {
          return await images.probeImages(url);
        } on EngineException {
          throw e;
        }
      }
    }

    _abandon = abandon;
    final result = await AsyncValue.guard<ProbeResult?>(
      () => withTimeLimit(
        read(),
        limit: probeTimeout,
        busy: () => setup?.value != null,
        onTimeout: () {
          abandon();
          return const EngineException(probeTimeoutError);
        },
      ),
    );
    if (_abandon == abandon) _abandon = null;
    if (ref.mounted) state = result;
  }
}

final probeProvider =
    NotifierProvider.autoDispose<ProbeNotifier, AsyncValue<ProbeResult?>>(
      ProbeNotifier.new,
    );
