import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/media.dart';
import '../../core/utils/web_url.dart';
import '../../core/utils/wikimedia.dart';
import '../../engine/engine_provider.dart';
import '../../engine/resolver/file_step.dart';
import '../../engine/resolver/media_step.dart';
import '../../engine/resolver/page_step.dart';
import '../../engine/resolver/pictures_step.dart';
import '../../engine/resolver/resolver.dart';
import '../settings/providers.dart';

export '../../core/utils/web_url.dart' show isWebLink;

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

  /// The steps tried so far by the read in progress; the last one is running.
  final steps = ValueNotifier<List<ResolveStep>>(const []);

  List<Resolver> _resolvers() {
    final images = ref.read(imagesProvider)
        ? ref.read(imageEngineProvider)
        : null;
    final web = ref.read(webClientProvider);
    return [
      MediaStep(ref.read(downloadEngineProvider), filesElsewhere: web != null),
      if (images != null) PicturesStep(images),
      if (web != null) FileStep(web),
      if (web != null) PageStep(web),
    ];
  }

  Future<void> probe(String link, {MediaKind kind = MediaKind.video}) async {
    state = const AsyncLoading();
    steps.value = const [];
    final setup = ref.read(engineSetupProvider);
    final chain = ResolverChain(
      _resolvers(),
      limit: probeTimeout,
      busy: () => setup?.value != null,
      onStep: (step) {
        if (ref.mounted) steps.value = [...steps.value, step];
      },
    );
    final abandon = chain.cancel;
    _abandon = abandon;
    final result = await AsyncValue.guard<ProbeResult?>(
      () => chain.resolve(ResolveContext(fixWikimediaLink(link), kind: kind)),
    );
    if (_abandon == abandon) _abandon = null;
    if (ref.mounted) state = result;
  }
}

final probeProvider =
    NotifierProvider.autoDispose<ProbeNotifier, AsyncValue<ProbeResult?>>(
      ProbeNotifier.new,
    );
