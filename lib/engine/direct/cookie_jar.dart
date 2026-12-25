/// The cookies of one read or download: the imported cookies.txt and what the
/// servers set on the way. Cookies are secrets: never log them.
class CookieJar {
  CookieJar([String? netscape]) {
    if (netscape != null) _parse(netscape);
  }

  final _cookies = <(String, String, String), _Cookie>{};

  void _parse(String text) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (var line in text.split('\n')) {
      line = line.replaceAll('\r', '');
      // The prefix marks a real cookie, not a comment.
      if (line.startsWith('#HttpOnly_')) line = line.substring(10);
      if (line.isEmpty || line.startsWith('#')) continue;
      final fields = line.split('\t');
      if (fields.length != 7) continue;
      final [domain, subdomains, path, secure, expiry, name, value] = fields;
      final expires = int.tryParse(expiry) ?? 0;
      if (expires != 0 && expires < now) continue;
      _put(
        _Cookie(
          name,
          value,
          domain.replaceFirst(RegExp(r'^\.'), '').toLowerCase(),
          path,
          secure: secure == 'TRUE',
          subdomains: subdomains == 'TRUE' || domain.startsWith('.'),
        ),
      );
    }
  }

  /// Takes a cookie a server at [from] sent. One for another site is ignored.
  void set(
    Uri from, {
    required String name,
    required String value,
    String? domain,
    String? path,
    bool secure = false,
  }) {
    final host = from.host.toLowerCase();
    final wanted = domain?.replaceFirst(RegExp(r'^\.'), '').toLowerCase();
    if (wanted != null && !_within(host, wanted)) return;
    // "com" and the like would reach every site.
    if (wanted != null && wanted != host && !wanted.contains('.')) return;
    _put(
      _Cookie(
        name,
        value,
        wanted ?? host,
        path ?? '/',
        secure: secure,
        subdomains: wanted != null,
      ),
    );
  }

  /// The `Cookie` header for [url], or null.
  String? headerFor(Uri url) {
    final host = url.host.toLowerCase();
    final path = url.path.isEmpty ? '/' : url.path;
    final sent = [
      for (final c in _cookies.values)
        if ((c.subdomains ? _within(host, c.domain) : host == c.domain) &&
            (!c.secure || url.scheme == 'https') &&
            _under(path, c.path))
          '${c.name}=${c.value}',
    ];
    return sent.isEmpty ? null : sent.join('; ');
  }

  void _put(_Cookie c) => _cookies[(c.domain, c.path, c.name)] = c;

  static bool _within(String host, String domain) =>
      host == domain || host.endsWith('.$domain');

  static bool _under(String path, String base) =>
      path == base ||
      path.startsWith(base.endsWith('/') ? base : '$base/') ||
      base.isEmpty;
}

class _Cookie {
  const _Cookie(
    this.name,
    this.value,
    this.domain,
    this.path, {
    required this.secure,
    required this.subdomains,
  });

  final String name;
  final String value;
  final String domain;
  final String path;
  final bool secure;
  final bool subdomains;
}
