import 'dart:async';
import 'dart:io';

import '../../core/utils/web_url.dart';
import '../download_engine.dart';
import 'cookie_jar.dart';

const maxRedirects = 10;

/// Says who asks. Sites that guard against bots refuse a client that claims to
/// be a browser and does not behave like one.
const userAgent = 'Mozilla/5.0 (compatible; Nagare/1.1)';

/// Tried once when the server refuses [userAgent]: some only serve browsers.
final browserAgent =
    'Mozilla/5.0 (${Platform.isAndroid ? 'Linux; Android 10; K' : 'Windows NT 10.0; Win64; x64'}) '
    'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36';

/// Windows fetches a root certificate only when one of its own programs needs
/// it, so ours can meet a good site it cannot check yet. Asking the site with
/// Windows' curl once lets the system decide and keep the certificate.
Future<bool> _fetchRootCertificate(Uri url) async {
  if (!Platform.isWindows) return false;
  final system = Platform.environment['SystemRoot'] ?? r'C:\Windows';
  try {
    final process = await Process.start('$system\\System32\\curl.exe', [
      '--silent',
      '--head',
      '--max-time',
      '15',
      '--output',
      'NUL',
      '--url',
      // The site only: no path, no query.
      url.origin,
    ]);
    unawaited(process.stdout.drain<void>());
    unawaited(process.stderr.drain<void>());
    return await process.exitCode == 0;
  } on ProcessException {
    return false;
  }
}

class WebResponse {
  const WebResponse(this.body, this.url);

  final HttpClientResponse body;

  /// Where the redirects ended.
  final Uri url;

  int get status => body.statusCode;

  String? header(String name) => body.headers[name]?.join(', ');

  /// The media type without its parameters, in lower case.
  String? get contentType =>
      header('content-type')?.split(';').first.trim().toLowerCase();

  /// Gives the connection up without reading on.
  void discard() => unawaited(body.listen((_) {}).cancel());
}

/// HTTP for our own reads and downloads, next to what yt-dlp does.
class WebClient {
  const WebClient({this.cookies});

  /// The imported cookies.txt, if any.
  final Future<String?> Function()? cookies;

  /// One read or download. [uncompress] for pages; files are kept as sent.
  Future<WebSession> open({bool uncompress = false}) async {
    final client = HttpClient()
      ..autoUncompress = uncompress
      ..connectionTimeout = const Duration(seconds: 15);
    return WebSession._(client, CookieJar(await cookies?.call()), uncompress);
  }
}

class WebSession {
  WebSession._(this._client, this._jar, this._uncompress);

  final HttpClient _client;
  final CookieJar _jar;
  final bool _uncompress;

  /// Ends every request of the session at once.
  void close() => _client.close(force: true);

  /// Follows at most [maxRedirects] redirects, only to http and https.
  Future<WebResponse> get(
    Uri url, {
    String? referer,
    String? range,
    String? ifRange,
  }) async {
    var target = url;
    for (var hops = 0; ; hops++) {
      if (!isWebUri(target)) {
        throw const EngineException(
          'Unsupported URL: only http and https links are opened',
        );
      }
      Future<WebResponse> send(String agent) =>
          _send(target, referer, range, ifRange, agent);
      WebResponse response;
      try {
        response = await send(userAgent);
      } on HandshakeException catch (e) {
        if (!'$e'.contains('CERTIFICATE_VERIFY_FAILED') ||
            !await _fetchRootCertificate(target)) {
          rethrow;
        }
        response = await send(userAgent);
      }
      if (response.status == 403) {
        response.discard();
        response = await send(browserAgent);
      }
      if (!const {301, 302, 303, 307, 308}.contains(response.status)) {
        return response;
      }
      final location = response.header('location');
      response.discard();
      if (location == null) {
        throw EngineException('HTTP Error ${response.status}');
      }
      if (hops >= maxRedirects) {
        throw const EngineException('Too many redirects');
      }
      target = target.resolve(location);
    }
  }

  Future<WebResponse> _send(
    Uri url,
    String? referer,
    String? range,
    String? ifRange,
    String agent,
  ) async {
    final request = await _client.getUrl(url);
    request.followRedirects = false;
    void add(String name, String? value) {
      if (value == null) return;
      try {
        request.headers.set(name, value);
      } on FormatException {
        // A cookie or address with characters no header takes.
      }
    }

    add('user-agent', agent);
    add('accept', '*/*');
    add('accept-language', 'en,en-US;q=0.9');
    if (!_uncompress) add('accept-encoding', 'identity');
    add('referer', referer);
    add('range', range);
    add('if-range', ifRange);
    add('cookie', _jar.headerFor(url));
    final body = await request.close().timeout(const Duration(seconds: 20));
    try {
      for (final c in body.cookies) {
        _jar.set(
          url,
          name: c.name,
          value: c.value,
          domain: c.domain,
          path: c.path,
          secure: c.secure,
        );
      }
    } on Object {
      // A broken Set-Cookie header is no reason to fail.
    }
    return WebResponse(body, url);
  }
}

/// The text of a failed request, such that `classifyError` can read it.
String webError(Object error) => switch (error) {
  EngineException(:final message) => message,
  TimeoutException() => 'Connection timed out',
  _ => '$error',
};
