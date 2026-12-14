const _known = {
  'youtube.com': 'YouTube',
  'youtu.be': 'YouTube',
  'tiktok.com': 'TikTok',
  'instagram.com': 'Instagram',
  'x.com': 'X',
  'twitter.com': 'X',
  'vk.com': 'VK',
  'soundcloud.com': 'SoundCloud',
};

/// Short site name of a link, or its host if the site is not listed.
String? sourceName(String url) {
  final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
  if (host.isEmpty) return null;
  for (final MapEntry(key: domain, value: name) in _known.entries) {
    if (host == domain || host.endsWith('.$domain')) return name;
  }
  return host.startsWith('www.') ? host.substring(4) : host;
}
