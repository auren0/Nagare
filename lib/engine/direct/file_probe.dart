import '../../core/models/media.dart';
import '../../core/utils/file_name.dart';
import '../download_engine.dart';
import 'web_client.dart';

const _pageTypes = {'text/html', 'application/xhtml+xml'};

/// Asks for the first byte only, to learn what is at [url]. Null if it is a
/// web page and not a file.
Future<FileInfo?> probeFile(
  WebSession session,
  String url, {
  String? referer,
}) async {
  final uri = Uri.parse(url);
  var response = await session.get(uri, referer: referer, range: 'bytes=0-0');
  // Some servers refuse ranges altogether, and an empty file has none.
  if (const {400, 405, 416, 501}.contains(response.status)) {
    response.discard();
    response = await session.get(uri, referer: referer);
  }
  response.discard();
  if (response.status >= 400) {
    throw EngineException('HTTP Error ${response.status}');
  }
  final disposition = response.header('content-disposition');
  final attachment =
      disposition?.trimLeft().toLowerCase().startsWith('attachment') ?? false;
  final type = response.contentType;
  if (!attachment && _pageTypes.contains(type)) return null;
  return FileInfo(
    url: url,
    title: nameFor(response.url, disposition: disposition, type: type),
    size: totalSize(response),
    contentType: type,
    referer: referer,
  );
}

/// The whole size of the file behind a full or a partial answer.
int? totalSize(WebResponse response) {
  if (response.status == 206) {
    // "bytes 0-0/1234"; a star means the server does not say.
    return int.tryParse(
      response.header('content-range')?.split('/').last.trim() ?? '',
    );
  }
  final length = response.body.contentLength;
  return length < 0 ? null : length;
}

/// The name a download is saved under: what the server says, else the end of
/// the address, made safe and given an extension.
String nameFor(Uri url, {String? disposition, String? type}) {
  var last = url.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
  // Scripts such as download.php name the program, not the file.
  if (last != null && RegExp(r'\.(php|aspx?|cgi|jsp)$').hasMatch(last)) {
    last = null;
  }
  var name = safeFileName(
    dispositionFileName(disposition) ?? last ?? '',
    fallback: url.host,
  );
  final extension = extensionForType(type);
  if (extension != null &&
      (extensionSuffix(name).isEmpty || name == url.host)) {
    name = safeFileName('$name.$extension');
  }
  return name;
}
