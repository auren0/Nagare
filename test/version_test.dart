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

  test('the build number follows the version and never goes down', () {
    final [major, minor, patch] = appVersion.split('.').map(int.parse).toList();
    expect(minor, lessThan(100));
    expect(patch, lessThan(100));
    final code = major * 10000 + minor * 100 + patch;
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('\nversion: $appVersion+$code'),
    );
    // Split builds made before this scheme reached 4002.
    expect(code, greaterThan(4002));
    expect(
      File('android/gradle.properties').readAsStringSync(),
      contains('\nforce-version-code-ignoring-abi=true'),
    );
  });
}
