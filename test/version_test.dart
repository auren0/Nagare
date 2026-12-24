import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/app/version.dart';

void main() {
  test('every place names the same version', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('\nversion: $appVersion+'),
    );
    expect(
      File('installer.iss').readAsStringSync(),
      contains('#define AppVersion "$appVersion"'),
    );
  });
}
