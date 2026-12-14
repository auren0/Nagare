// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navLibrary => 'Library';

  @override
  String get navQueue => 'Queue';

  @override
  String get navSettings => 'Settings';

  @override
  String get addLinkHint => 'Paste a link';

  @override
  String get paste => 'Paste';

  @override
  String get find => 'Find';

  @override
  String get preparing => 'Preparing…';

  @override
  String get download => 'Download';

  @override
  String get video => 'Video';

  @override
  String get audio => 'Audio';

  @override
  String get subtitles => 'Subtitles';

  @override
  String get invalidLink => 'Enter a link that starts with http:// or https://';

  @override
  String get probeFailed => 'Could not read this link';

  @override
  String get addedToQueue => 'Added to the queue';

  @override
  String playlistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '$count item',
    );
    return '$_temp0';
  }

  @override
  String get libraryEmpty => 'Nothing here yet';

  @override
  String get queueEmpty => 'No downloads';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusRunning => 'Downloading';

  @override
  String get statusProcessing => 'Processing';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusDone => 'Done';

  @override
  String get statusFailed => 'Failed';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get retry => 'Retry';

  @override
  String get remove => 'Remove';

  @override
  String get playerStub => 'The player is not ready yet';

  @override
  String get notFound => 'File not found';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get engineVersion => 'Engine version';

  @override
  String get debug => 'Debug';

  @override
  String get updateEngine => 'Update yt-dlp';

  @override
  String get cookies => 'Cookies';

  @override
  String get cookiesImported => 'cookies.txt imported';

  @override
  String get cookiesMissing => 'No cookies';

  @override
  String get cookiesImport => 'Import cookies.txt';

  @override
  String get openFile => 'Open';

  @override
  String sizeMb(String value) {
    return '$value MB';
  }

  @override
  String sizeGb(String value) {
    return '$value GB';
  }
}
