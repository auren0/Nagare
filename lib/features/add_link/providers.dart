import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/media.dart';
import '../../engine/engine_provider.dart';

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

/// Null data means nothing has been probed yet.
class ProbeNotifier extends Notifier<AsyncValue<ProbeResult?>> {
  @override
  AsyncValue<ProbeResult?> build() => const AsyncData(null);

  Future<void> probe(String url) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard<ProbeResult?>(
      () => ref.read(downloadEngineProvider).probe(url),
    );
    if (ref.mounted) state = result;
  }
}

final probeProvider =
    NotifierProvider.autoDispose<ProbeNotifier, AsyncValue<ProbeResult?>>(
      ProbeNotifier.new,
    );
