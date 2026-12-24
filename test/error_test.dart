import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/utils/error_kind.dart';

void main() {
  test('raw messages of the tools are told apart', () {
    const cases = {
      'Unsupported URL: https://x': ErrorKind.unsupported,
      '[youtube] a: Private video. Sign in if you\'ve been granted access':
          ErrorKind.loginRequired,
      '[youtube] a: Sign in to confirm your age': ErrorKind.ageRestricted,
      '[youtube] a: Video unavailable': ErrorKind.unavailable,
      'Unable to download webpage: HTTP Error 404: Not Found':
          ErrorKind.unavailable,
      'unable to download video data: HTTP Error 403: Forbidden':
          ErrorKind.forbidden,
      'Unable to download webpage: <urlopen error [Errno 7] No address '
              'associated with hostname>':
          ErrorKind.network,
      '[Instagram] a: Requested content is not available, rate-limit reached '
              'or login required':
          ErrorKind.loginRequired,
      '[generic] a: No video formats found!': ErrorKind.noMedia,
      'No pictures at this link': ErrorKind.noPictures,
      "[download][error] HttpError: '429 Too Many Requests' (HTTP Error 429)":
          ErrorKind.tooManyRequests,
      'OSError: [Errno 28] No space left on device': ErrorKind.noSpace,
      timeLimitError: ErrorKind.timeLimit,
      'something new': ErrorKind.unknown,
    };
    for (final MapEntry(key: raw, value: kind) in cases.entries) {
      expect(classifyError(raw), kind, reason: raw);
    }
  });
}
