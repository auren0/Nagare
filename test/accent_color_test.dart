import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/engine/desktop/accent_color.dart';

void main() {
  test('the accent color is read from reg query as ARGB', () {
    const output = '''
HKEY_CURRENT_USER\\SOFTWARE\\Microsoft\\Windows\\DWM
    AccentColor    REG_DWORD    0xffd77800
''';
    expect(parseAccentColor(output), 0xFF0078D7);
    expect(parseAccentColor('ERROR: not found'), isNull);
  });
}
