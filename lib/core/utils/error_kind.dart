/// What went wrong, read from the raw text of yt-dlp, gallery-dl or our own
/// engines. The raw text stays stored; this only picks what to tell the user.
enum ErrorKind {
  timeLimit,
  noSpace,
  unsupported,
  probeTimeout,
  badCookies,
  noApp,
  fileGone,
  drm,
  ageRestricted,
  geoBlocked,
  loginRequired,
  tooManyRequests,
  forbidden,
  notStarted,
  unavailable,
  network,
  noPictures,
  noMedia,
  nothingFound,
  unknown,
}

/// Stored for a task that Android's limit on background work paused.
const timeLimitError = 'Android: foreground service time limit reached';

/// The link was not read within the time limit.
const probeTimeoutError = 'Reading the link took too long';

/// Lower-case fragments, checked in the order of [ErrorKind].
const _signs = <ErrorKind, List<String>>{
  ErrorKind.timeLimit: ['foreground service time limit'],
  ErrorKind.noSpace: ['no space left', 'enospc', 'errno 28'],
  ErrorKind.unsupported: ['unsupported url'],
  ErrorKind.probeTimeout: ['reading the link took too long'],
  ErrorKind.badCookies: ['not a netscape', 'invalid netscape'],
  ErrorKind.noApp: ['no app can open'],
  ErrorKind.fileGone: ['file no longer exists'],
  ErrorKind.drm: ['drm protect', 'drm-protect'],
  ErrorKind.ageRestricted: [
    'confirm your age',
    'age-restricted',
    'age restricted',
    'inappropriate for some users',
  ],
  ErrorKind.geoBlocked: [
    'geo restrict',
    'geo-restrict',
    'georestrict',
    'available in your country',
    'it in your country',
    'from your location',
  ],
  ErrorKind.loginRequired: [
    'private video',
    'video is private',
    'login required',
    'log in',
    'logged-in',
    'sign in',
    'registered users',
    '--cookies',
    'authorizationerror',
    'authenticationerror',
    'authrequired',
    'members-only',
    'http error 401',
    '401 unauthorized',
  ],
  ErrorKind.tooManyRequests: [
    'http error 429',
    'too many requests',
    'rate-limit',
    'rate limit',
  ],
  ErrorKind.forbidden: ['http error 403', '403 forbidden'],
  ErrorKind.notStarted: [
    'live event will begin',
    'premieres in',
    'is offline',
    'not currently live',
  ],
  ErrorKind.unavailable: [
    'http error 404',
    'http error 410',
    '404 not found',
    '410 gone',
    'notfounderror',
    'video unavailable',
    'video is unavailable',
    'video is not available',
    'has been removed',
    'no longer available',
    'does not exist',
    'has been terminated',
  ],
  ErrorKind.network: [
    'getaddrinfo',
    'name resolution',
    'no address associated',
    'unable to resolve',
    'failed to resolve',
    'timed out',
    'connection refused',
    'connection reset',
    'connection aborted',
    'connection closed',
    'connectionerror',
    'network is unreachable',
    'failed to establish',
    'urlopen error',
    'max retries',
    'socketexception',
    'ssl:',
    'certificate verify',
    'failed host lookup',
    'handshakeexception',
    'clientexception',
  ],
  ErrorKind.noPictures: ['no pictures at this link'],
  ErrorKind.noMedia: [
    'no video formats',
    'no video could be found',
    'no media found',
    'there is no video',
    'does not contain a video',
    'requested format is not available',
  ],
  ErrorKind.nothingFound: ['nothing to download'],
};

ErrorKind classifyError(String raw) {
  final text = raw.toLowerCase();
  for (final MapEntry(key: kind, value: signs) in _signs.entries) {
    if (signs.any(text.contains)) return kind;
  }
  return ErrorKind.unknown;
}
