import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/media.dart';
import '../../engine/engine_provider.dart';

bool isWebLink(String text) {
  final uri = Uri.tryParse(text);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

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
