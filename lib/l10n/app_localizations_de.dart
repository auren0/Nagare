// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get navLibrary => 'Mediathek';

  @override
  String get navQueue => 'Warteschlange';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get addLinkHint => 'Link einfügen';

  @override
  String get paste => 'Einfügen';

  @override
  String get find => 'Suchen';

  @override
  String get preparing => 'Wird vorbereitet…';

  @override
  String get download => 'Herunterladen';

  @override
  String get video => 'Video';

  @override
  String get audio => 'Audio';

  @override
  String get subtitles => 'Untertitel';

  @override
  String get invalidLink =>
      'Gib einen Link ein, der mit http:// oder https:// beginnt';

  @override
  String get probeFailed => 'Dieser Link konnte nicht gelesen werden';

  @override
  String get addedToQueue => 'Zur Warteschlange hinzugefügt';

  @override
  String playlistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '$count Element',
    );
    return '$_temp0';
  }

  @override
  String get libraryEmpty => 'Noch nichts hier';

  @override
  String get queueEmpty => 'Keine Downloads';

  @override
  String get statusQueued => 'Wartet';

  @override
  String get statusRunning => 'Wird geladen';

  @override
  String get statusProcessing => 'Wird verarbeitet';

  @override
  String get statusPaused => 'Pausiert';

  @override
  String get statusDone => 'Fertig';

  @override
  String get statusFailed => 'Fehlgeschlagen';

  @override
  String get pause => 'Pausieren';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get retry => 'Wiederholen';

  @override
  String get remove => 'Entfernen';

  @override
  String get playerStub => 'Der Player ist noch nicht fertig';

  @override
  String get notFound => 'Datei nicht gefunden';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'System';

  @override
  String get engineVersion => 'Engine-Version';

  @override
  String get debug => 'Debug';

  @override
  String get updateEngine => 'yt-dlp aktualisieren';

  @override
  String get cookies => 'Cookies';

  @override
  String get cookiesImported => 'cookies.txt importiert';

  @override
  String get cookiesMissing => 'Keine Cookies';

  @override
  String get cookiesImport => 'cookies.txt importieren';

  @override
  String get openFile => 'Öffnen';

  @override
  String sizeMb(String value) {
    return '$value MB';
  }

  @override
  String sizeGb(String value) {
    return '$value GB';
  }
}
