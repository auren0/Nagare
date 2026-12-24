import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/core/utils/error_kind.dart';
import 'package:nagare/engine/download_engine.dart';
import 'package:nagare/engine/engine_provider.dart';
import 'package:nagare/features/add_link/providers.dart';

import 'fake_engine.dart';

/// Never answers, and remembers that it was told to stop.
class _Silent extends FakeDownloadEngine {
  var cancelled = 0;

  @override
  Future<ProbeResult> probe(String url) => Completer<ProbeResult>().future;

  @override
  Future<void> cancelProbe() async => cancelled++;
}

void main() {
  ProviderContainer container(_Silent engine) => ProviderContainer(
    overrides: [downloadEngineProvider.overrideWithValue(engine)],
  );

  testWidgets('a silent link gives up after the limit', (tester) async {
    final engine = _Silent();
    final read = container(engine);
    addTearDown(read.dispose);
    final watch = read.listen(probeProvider, (_, _) {});
    unawaited(read.read(probeProvider.notifier).probe('https://example.com/a'));

    await tester.pump(probeTimeout - const Duration(seconds: 1));
    expect(watch.read().isLoading, isTrue);
    await tester.pump(const Duration(seconds: 2));

    final error = watch.read().error! as EngineException;
    expect(classifyError(error.message), ErrorKind.probeTimeout);
    expect(engine.cancelled, 1);
  });

  testWidgets('closing the sheet stops the read', (tester) async {
    final engine = _Silent();
    final read = container(engine);
    addTearDown(read.dispose);
    final watch = read.listen(probeProvider, (_, _) {});
    unawaited(read.read(probeProvider.notifier).probe('https://example.com/a'));
    await tester.pump();

    watch.close();
    // Disposal is scheduled, not immediate.
    await tester.pump(const Duration(milliseconds: 100));
    expect(engine.cancelled, 1);
    await tester.pump(probeTimeout);
  });
}
