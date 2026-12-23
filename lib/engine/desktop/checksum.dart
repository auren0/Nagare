import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// The SHA-256 published for [asset], in lower case. Reads both `sha256sum`
/// lists and the PowerShell `Get-FileHash` table that deno ships for Windows.
String? findChecksum(String text, String asset) {
  final entry = RegExp(r'^([0-9a-fA-F]{64})\s+\*?(.+)$');
  for (final line in const LineSplitter().convert(text)) {
    final match = entry.firstMatch(line.trim());
    if (match != null && match[2] == asset) return match[1]!.toLowerCase();
  }
  final hash = RegExp(
    r'^\s*Hash\s*:\s*([0-9a-fA-F]{64})\s*$',
    multiLine: true,
  ).firstMatch(text);
  final path = RegExp(
    r'^\s*Path\s*:\s*(.+?)\s*$',
    multiLine: true,
  ).firstMatch(text);
  if (hash == null || path == null) return null;
  if (path[1]!.split(RegExp(r'[\\/]')).last != asset) return null;
  return hash[1]!.toLowerCase();
}

Future<String> sha256Of(File file) async =>
    (await sha256.bind(file.openRead()).first).toString();
