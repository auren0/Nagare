/// Only such addresses are ever opened or followed.
bool isWebUri(Uri uri) =>
    (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;

bool isWebLink(String text) {
  final uri = Uri.tryParse(text);
  return uri != null && isWebUri(uri);
}
