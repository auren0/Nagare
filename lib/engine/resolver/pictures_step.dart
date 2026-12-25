import '../../core/models/media.dart';
import '../image_engine.dart';
import 'resolver.dart';

/// gallery-dl, for pictures and GIFs. Only there if the user switched it on.
class PicturesStep implements Resolver {
  PicturesStep(this.images);

  final ImageEngine images;

  @override
  ResolveStep get step => ResolveStep.pictures;

  @override
  bool applies(ResolveContext context) => true;

  @override
  Future<ProbeResult?> resolve(ResolveContext context) =>
      images.probeImages(context.url);

  @override
  Future<void> cancel() => images.cancelProbe();
}
