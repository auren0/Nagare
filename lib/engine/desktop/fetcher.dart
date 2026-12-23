import 'dart:convert';
import 'dart:io';

abstract interface class Fetcher {
  Future<String> text(Uri url);

  /// [onProgress] gets 0..1, or null if the size is unknown.
  Future<void> file(
    Uri url,
    File target,
    void Function(double? fraction) onProgress,
  );
}

class HttpFetcher implements Fetcher {
  static const _stall = Duration(seconds: 60);

  final _client = HttpClient()
    ..userAgent = 'Nagare'
    ..connectionTimeout = const Duration(seconds: 30);

  Future<HttpClientResponse> _get(Uri url) async {
    final request = await _client.getUrl(url);
    final response = await request.close().timeout(_stall);
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException('HTTP ${response.statusCode}', uri: url);
    }
    return response;
  }

  @override
  Future<String> text(Uri url) async =>
      (await _get(url)).timeout(_stall).transform(utf8.decoder).join();

  @override
  Future<void> file(
    Uri url,
    File target,
    void Function(double? fraction) onProgress,
  ) async {
    final response = await _get(url);
    final total = response.contentLength;
    var received = 0;
    final sink = target.openWrite();
    try {
      await sink.addStream(
        response.timeout(_stall).map((chunk) {
          received += chunk.length;
          onProgress(total > 0 ? received / total : null);
          return chunk;
        }),
      );
    } finally {
      await sink.close();
    }
  }
}
