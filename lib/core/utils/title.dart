import 'source_name.dart';

final _wordy = RegExp(r'[\p{L}\p{N}]', unicode: true);

/// Hashes, UUIDs and long numbers: ids that say nothing to a reader.
final _machine = RegExp(
  r'^([0-9a-f]{16,}|\d{10,}|[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12})$',
  caseSensitive: false,
);

/// [title] if a person can read it, else null. [id] is the site's own id:
/// extractors use it as the title when the page has none.
String? readableTitle(Object? title, {Object? id}) {
  final text = title?.toString().trim() ?? '';
  if (!_wordy.hasMatch(text) || _machine.hasMatch(text)) return null;
  final isId =
      text == id?.toString() &&
      text.length >= 8 &&
      !text.contains(' ') &&
      text.contains(RegExp(r'\d'));
  return isId ? null : text;
}

/// Stands in for a missing title: who posted it and where, such as
/// "GIPHY · Pinterest", or else "Pinterest GIF". Has no words to translate.
String fallbackTitle({String? uploader, String? source, String? extension}) {
  final name = readableTitle(uploader);
  final gif = extension?.toLowerCase() == 'gif' ? 'GIF' : null;
  if (name != null) return [name, ?source].join(' · ');
  final title = [?source, ?gif].join(' ');
  return title.isEmpty ? 'Nagare' : title;
}

/// The title to show for what was found at [url].
String titleFor(
  String url, {
  Object? title,
  Object? id,
  String? uploader,
  String? extension,
}) =>
    readableTitle(title, id: id) ??
    fallbackTitle(
      uploader: uploader,
      source: sourceName(url),
      extension: extension,
    );
