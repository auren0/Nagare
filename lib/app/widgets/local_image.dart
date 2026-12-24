import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ContentReader = Future<Uint8List> Function(String uri);

/// Reads a `content://` URI; null where downloads are plain files.
final contentReaderProvider = Provider<ContentReader?>((ref) => null);

/// A downloaded picture, whether it is a file or in Android's media store.
ImageProvider localImage(WidgetRef ref, String path) {
  final read = ref.read(contentReaderProvider);
  return read != null && path.startsWith('content://')
      ? ContentImage(path, read)
      : FileImage(File(path));
}

@immutable
class ContentImage extends ImageProvider<ContentImage> {
  const ContentImage(this.uri, this.read);

  final String uri;
  final ContentReader read;

  @override
  Future<ContentImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    ContentImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async =>
      decode(await ui.ImmutableBuffer.fromUint8List(await read(uri)));

  @override
  bool operator ==(Object other) => other is ContentImage && other.uri == uri;

  @override
  int get hashCode => uri.hashCode;
}
