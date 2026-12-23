/// Sites recognised from a link, with their domains. The name is what the
/// library stores; logos and colors are in `app/widgets/source_logo.dart`.
const knownSources = <String, List<String>>{
  'YouTube': ['youtube.com', 'youtu.be', 'youtube-nocookie.com'],
  'TikTok': ['tiktok.com'],
  'Instagram': ['instagram.com', 'instagr.am'],
  'Pinterest': ['pinterest.com', 'pin.it'],
  'X': ['x.com', 'twitter.com'],
  'Facebook': ['facebook.com', 'fb.watch', 'fb.com'],
  'Reddit': ['reddit.com', 'redd.it'],
  'Twitch': ['twitch.tv'],
  'Vimeo': ['vimeo.com'],
  'SoundCloud': ['soundcloud.com'],
  'VK': ['vk.com', 'vk.ru', 'vkvideo.ru'],
  'OK': ['ok.ru'],
  'Rutube': ['rutube.ru'],
  'Dailymotion': ['dailymotion.com', 'dai.ly'],
  'Bilibili': ['bilibili.com', 'bilibili.tv', 'b23.tv'],
  'Bandcamp': ['bandcamp.com'],
  'Mixcloud': ['mixcloud.com'],
  'Tumblr': ['tumblr.com'],
  'Snapchat': ['snapchat.com'],
  'Telegram': ['t.me'],
  'Kick': ['kick.com'],
  'Streamable': ['streamable.com'],
};

/// Pinterest also lives on country domains such as pinterest.de or .co.uk.
final _pinterest = RegExp(r'(^|\.)pinterest\.((com?\.)?[a-z]{2})$');

/// Short site name of a link, or its host if the site is not listed.
String? sourceName(String url) {
  final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
  if (host.isEmpty) return null;
  for (final MapEntry(key: name, value: domains) in knownSources.entries) {
    for (final domain in domains) {
      if (host == domain || host.endsWith('.$domain')) return name;
    }
  }
  if (_pinterest.hasMatch(host)) return 'Pinterest';
  return host.startsWith('www.') ? host.substring(4) : host;
}
