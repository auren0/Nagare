/// Names of downloaded files. They come from servers and pages, so nothing in
/// them is trusted.
library;

import 'dart:convert';

/// Characters no file system takes, and control characters.
final _forbidden = RegExp(r'[<>:"/\\|?*\x00-\x1f\x7f-\x9f]');

/// Invisible direction marks can make "fdp.exe" read as "exe.pdf".
final _invisible = RegExp('[\u200b-\u200f\u202a-\u202e\u2066-\u2069\ufeff]');

/// Device names Windows keeps for itself, with or without an extension.
final _reserved = RegExp(
  r'^(con|prn|aux|nul|com[0-9¹²³]|lpt[0-9¹²³]|conin\$|conout\$)( *\..*)?$',
  caseSensitive: false,
);

/// Short enough for Windows paths and the 255 bytes of Android.
const _maxLength = 140;
const _maxBytes = 220;

/// A name that is safe to create in one folder: no path, no reserved word.
String safeFileName(String raw, {String fallback = 'file'}) {
  var name = raw
      .split(RegExp(r'[/\\]'))
      .lastWhere((part) => part.trim().isNotEmpty, orElse: () => '')
      .replaceAll(_invisible, '')
      .replaceAll(_forbidden, '_')
      .trim();
  // Windows drops trailing dots and spaces; leading dots hide a file.
  name = name.replaceAll(RegExp(r'^[. ]+|[. ]+$'), '');
  if (name.isEmpty) return fallback;
  if (_reserved.hasMatch(name)) name = '_$name';
  return _shorten(name);
}

/// Cuts the stem, keeping the extension.
String _shorten(String name) {
  bool fits(String text) =>
      text.length <= _maxLength && utf8.encode(text).length <= _maxBytes;
  if (fits(name)) return name;
  final extension = extensionSuffix(name);
  final stem = name.substring(0, name.length - extension.length).runes.toList();
  while (stem.isNotEmpty && !fits('${String.fromCharCodes(stem)}$extension')) {
    stem.removeLast();
  }
  return '${String.fromCharCodes(stem).trimRight()}$extension';
}

/// ".ext" of a name, or nothing if what follows the dot is no extension.
String extensionSuffix(String name) =>
    RegExp(r'\.[A-Za-z0-9]{1,8}$').firstMatch(name)?[0] ?? '';

/// The name without its extension.
String stemOf(String name) =>
    name.substring(0, name.length - extensionSuffix(name).length);

/// Programs, installers and scripts: these can harm the device when opened.
const riskyExtensions = {
  'exe', 'msi', 'apk', 'bat', 'ps1', 'sh', 'jar', 'scr', //
  'cmd', 'com', 'cpl', 'pif', 'vbs', 'vbe', 'js', 'jse', 'wsf', 'wsh', 'hta',
  'lnk', 'url', 'reg', 'inf', 'msp', 'msix', 'msixbundle', 'appx',
  'appxbundle', 'appinstaller', 'psm1', 'scf', 'chm', 'apks', 'xapk', 'apkm',
  'appimage', 'deb', 'rpm', 'run',
};

bool isRiskyExtension(String? extension) =>
    riskyExtensions.contains(extension?.toLowerCase());

/// Judged by what the file system will do with the name.
bool isRiskyName(String name) {
  final suffix = extensionSuffix(safeFileName(name));
  return suffix.isNotEmpty && isRiskyExtension(suffix.substring(1));
}

/// Types to put behind a name that has no extension.
const _extensionOfType = {
  'application/pdf': 'pdf',
  'application/zip': 'zip',
  'application/x-zip-compressed': 'zip',
  'application/gzip': 'gz',
  'application/x-7z-compressed': '7z',
  'application/vnd.rar': 'rar',
  'application/json': 'json',
  'application/epub+zip': 'epub',
  'application/vnd.android.package-archive': 'apk',
  'application/x-msdownload': 'exe',
  'application/vnd.microsoft.portable-executable': 'exe',
  'application/x-msi': 'msi',
  'application/x-sh': 'sh',
  'application/java-archive': 'jar',
  'audio/mpeg': 'mp3',
  'audio/mp4': 'm4a',
  'audio/ogg': 'ogg',
  'audio/wav': 'wav',
  'audio/x-wav': 'wav',
  'audio/flac': 'flac',
  'video/mp4': 'mp4',
  'video/webm': 'webm',
  'video/quicktime': 'mov',
  'video/x-matroska': 'mkv',
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/gif': 'gif',
  'image/webp': 'webp',
  'image/svg+xml': 'svg',
  'text/plain': 'txt',
  'text/html': 'html',
  'text/csv': 'csv',
};

String? extensionForType(String? contentType) =>
    _extensionOfType[contentType?.split(';').first.trim().toLowerCase()];

/// The file name a `Content-Disposition` header asks for, not yet sanitized.
String? dispositionFileName(String? header) {
  if (header == null) return null;
  // RFC 5987, for names beyond ASCII: filename*=UTF-8''%e2%82%ac.txt
  final extended = RegExp(
    r"filename\*\s*=\s*([\w-]+)'[^']*'([^;\s]+)",
    caseSensitive: false,
  ).firstMatch(header);
  if (extended != null) {
    try {
      final charset = extended[1]!.toLowerCase();
      return Uri.decodeQueryComponent(
        // A plus sign is itself here, not a space.
        extended[2]!.replaceAll('+', '%2B'),
        encoding: charset == 'utf-8' ? utf8 : latin1,
      );
    } on Object {
      // Broken escapes: the plain name, if any, still counts.
    }
  }
  final plain = RegExp(
    r'filename\s*=\s*(?:"((?:\\.|[^"\\])*)"|([^;]+))',
    caseSensitive: false,
  ).firstMatch(header);
  final name = plain?[1]?.replaceAll(RegExp(r'\\(?=["\\])'), '') ?? plain?[2];
  if (name == null) return null;
  // Headers arrive as Latin-1; many servers send UTF-8 bytes all the same.
  try {
    return utf8.decode(latin1.encode(name.trim()));
  } on Object {
    return name.trim();
  }
}
