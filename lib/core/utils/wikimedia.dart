import '../models/media.dart';

/// The thumbnail widths upload.wikimedia.org still renders on request.
const _widths = [20, 40, 60, 120, 250, 330, 500, 960, 1280, 1920, 3840];

/// Wikimedia answers a thumbnail link of any other width with HTTP 400, so such
/// a link becomes the original picture. Originals we cannot show (SVG, TIFF)
/// keep the thumbnail, at the next allowed width. Other links are untouched.
String fixWikimediaLink(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host != 'upload.wikimedia.org') return url;
  // /wikipedia/<wiki>/thumb/a/ab/<name>/<width>px-<name>
  final segments = uri.pathSegments;
  if (segments.length != 7 || segments[2] != 'thumb') return url;
  final size = RegExp(r'^(.*?)(\d+)px-').firstMatch(segments.last);
  if (size == null) return url;
  final width = int.parse(size[2]!);
  if (_widths.contains(width)) return url;

  if (isImagePath(segments[5])) {
    return uri
        .replace(pathSegments: [...segments.take(2), ...segments.sublist(3, 6)])
        .toString();
  }
  final allowed = _widths.firstWhere(
    (w) => w > width,
    orElse: () => _widths.last,
  );
  final name =
      '${size[1]}${allowed}px-${segments.last.substring(size[0]!.length)}';
  return uri.replace(pathSegments: [...segments.take(6), name]).toString();
}
