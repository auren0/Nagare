import '../../core/models/media.dart';
import '../download_engine.dart';
import 'resolver.dart';

/// yt-dlp, with its generic extractor for embedded videos and streams.
class MediaStep implements Resolver {
  MediaStep(this.engine, {this.filesElsewhere = false});

  final DownloadEngine engine;

  /// A later step downloads plain files as they are.
  final bool filesElsewhere;

  @override
  ResolveStep get step => ResolveStep.media;

  @override
  bool applies(ResolveContext context) => true;

  @override
  Future<ProbeResult?> resolve(ResolveContext context) async {
    final result = await engine.probe(context.url);
    if (result case PlaylistInfo(entries: [])) return null;
    if (result case MediaInfo(:final directExtension?) when filesElsewhere) {
      final video = videoExtensions.contains(directExtension);
      // Taking the sound out of a video is still yt-dlp's work.
      if (context.kind == MediaKind.audio && video) return result;
      context.fileExtension = directExtension;
      if (video || audioExtensions.contains(directExtension)) {
        context.fallback = result;
      }
      return null;
    }
    return result;
  }

  @override
  Future<void> cancel() => engine.cancelProbe();
}
