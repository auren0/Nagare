import '../core/models/library_item.dart';
import '../core/models/media.dart';

/// Made-up content shown until real downloads exist (stage 3).
final sampleLibrary = [
  LibraryItem(
    id: 'sample-1',
    resolution: 1080,
    format: 'mp4',
    source: 'YouTube',
    title: 'Mountain river at dawn',
    uploader: 'Field Notes',
    kind: MediaKind.video,
    duration: const Duration(minutes: 12, seconds: 40),
    sizeBytes: 310 * 1024 * 1024,
    addedAt: DateTime(2026, 12, 10),
  ),
  LibraryItem(
    id: 'sample-2',
    source: 'SoundCloud',
    title: 'Rain on a tin roof',
    uploader: 'Quiet Hours',
    kind: MediaKind.audio,
    duration: const Duration(hours: 1, minutes: 2, seconds: 5),
    sizeBytes: 58 * 1024 * 1024,
    addedAt: DateTime(2026, 12, 8),
  ),
  LibraryItem(
    id: 'sample-3',
    resolution: 1080,
    format: 'mp4',
    source: 'YouTube',
    title: 'How paper lanterns are made',
    uploader: 'Workshop',
    kind: MediaKind.video,
    duration: const Duration(minutes: 7, seconds: 3),
    sizeBytes: 145 * 1024 * 1024,
    addedAt: DateTime(2026, 12, 1),
  ),
];
