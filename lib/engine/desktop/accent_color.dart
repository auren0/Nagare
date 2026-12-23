import 'dart:io';

/// The Windows accent color as ARGB, or null if it cannot be read.
Future<int?> readAccentColor() async {
  try {
    final result = await Process.run('reg', const [
      'query',
      r'HKCU\SOFTWARE\Microsoft\Windows\DWM',
      '/v',
      'AccentColor',
    ]);
    return result.exitCode == 0 ? parseAccentColor('${result.stdout}') : null;
  } on ProcessException {
    return null;
  }
}

/// `reg query` output; the value is stored as 0xAABBGGRR.
int? parseAccentColor(String output) {
  final hex = RegExp(r'AccentColor\s+REG_DWORD\s+0x([0-9a-fA-F]{1,8})')
      .firstMatch(output)
      ?.group(1);
  if (hex == null) return null;
  final abgr = int.parse(hex, radix: 16);
  return 0xFF000000 |
      (abgr & 0xFF) << 16 |
      (abgr & 0xFF00) |
      (abgr >> 16) & 0xFF;
}
