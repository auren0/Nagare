import '../core/models/media.dart';

/// Optional support for picture links, through gallery-dl. Downloads of
/// [MediaKind.image] go through the download engine like any other.
abstract interface class ImageEngine {
  bool get installed;

  /// What switching it on downloads, roughly.
  int get megabytes;

  /// Downloads and verifies the program if it is missing.
  Future<void> install();

  /// Downloads it again if there is a newer release.
  Future<void> update();

  /// Throws `EngineException` if the link has no pictures.
  Future<ImageSet> probeImages(String url);

  /// Stops every [probeImages] in progress.
  Future<void> cancelProbe();
}
