// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String playlistSelected(int selected, int total) {
    return '$selected von $total ausgewählt';
  }

  @override
  String get selectNone => 'Nichts auswählen';

  @override
  String downloadCount(int count) {
    return 'Herunterladen ($count)';
  }

  @override
  String playlistDone(int done, int total) {
    return '$done von $total fertig';
  }

  @override
  String playlistFailed(int count) {
    return '$count fehlgeschlagen';
  }

  @override
  String get pauseAll => 'Alle anhalten';

  @override
  String get resumeAll => 'Alle fortsetzen';

  @override
  String get showItems => 'Elemente zeigen';

  @override
  String get hideItems => 'Einklappen';

  @override
  String get search => 'Suchen';

  @override
  String get clearSearch => 'Leeren';

  @override
  String get sort => 'Sortieren';

  @override
  String get sortNewest => 'Neueste zuerst';

  @override
  String get sortOldest => 'Älteste zuerst';

  @override
  String get sortName => 'Nach Name';

  @override
  String get sortSize => 'Größte zuerst';

  @override
  String get rename => 'Umbenennen';

  @override
  String get titleLabel => 'Titel';

  @override
  String missingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien fehlen',
      one: '$count Datei fehlt',
    );
    return '$_temp0';
  }

  @override
  String get cleanUp => 'Aufräumen';

  @override
  String removedMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Einträge ohne Datei entfernt',
      one: '$count Eintrag ohne Datei entfernt',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Rückgängig';

  @override
  String get deleteOneTitle => 'Löschen?';

  @override
  String get remove => 'Entfernen';

  @override
  String get themeOled => 'OLED (reines Schwarz)';

  @override
  String get fontsCredit => 'Schriftarten';

  @override
  String get delete => 'Löschen';

  @override
  String get removeFromList => 'Nur aus der Liste entfernen';

  @override
  String get removeFromListDesc => 'Die Datei bleibt auf dem Gerät';

  @override
  String get deleteFile => 'Datei mit löschen';

  @override
  String get deleteFileDesc => 'Die Datei wird vom Gerät gelöscht';

  @override
  String get deleteFileRecycle => 'Die Datei kommt in den Papierkorb';

  @override
  String get deleteUnfinished => 'Download löschen';

  @override
  String get deleteUnfinishedDesc => 'Stoppt ihn und entfernt Teildateien';

  @override
  String get select => 'Auswählen';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get volume => 'Lautstärke';

  @override
  String get homeHint =>
      'Link einfügen, um Video, Audio oder eine Datei zu laden';

  @override
  String deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente löschen?',
      one: '$count Element löschen?',
    );
    return '$_temp0';
  }

  @override
  String selected(int count) {
    return '$count ausgewählt';
  }

  @override
  String deleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien konnten nicht gelöscht werden',
      one: '$count Datei konnte nicht gelöscht werden',
    );
    return '$_temp0';
  }

  @override
  String get etaUnderMinute => 'weniger als eine Minute übrig';

  @override
  String etaMinutes(int count) {
    return 'noch etwa $count Min.';
  }

  @override
  String etaHours(int hours, int minutes) {
    return 'noch etwa $hours Std. $minutes Min.';
  }

  @override
  String get clipboardEmpty => 'Zwischenablage ist leer';

  @override
  String get noLinkInClipboard => 'Kein Link in der Zwischenablage';

  @override
  String get closeMessage => 'Schließen';

  @override
  String get hideCard => 'Von der Startseite ausblenden';

  @override
  String get images => 'Bilder';

  @override
  String get imagesAndGifs => 'Bilder und GIFs';

  @override
  String get imagesSwitch => 'Bilder herunterladen';

  @override
  String imagesDescription(String size) {
    return 'Pinterest und andere Bildlinks. Lädt gallery-dl herunter ($size).';
  }

  @override
  String get updateGalleryDl => 'gallery-dl aktualisieren';

  @override
  String get imagesHint =>
      'Für Bilder unter Einstellungen > Allgemein „Bilder und GIFs“ einschalten.';

  @override
  String get galleryCredit =>
      'Lädt Bilder herunter. Von Mike Fährmann, läuft als eigenes Programm.';

  @override
  String get viewImage => 'Ansehen';

  @override
  String get previous => 'Zurück';

  @override
  String get next => 'Weiter';

  @override
  String get play => 'Abspielen';

  @override
  String get appSection => 'App';

  @override
  String get engine => 'Download-Engine';

  @override
  String get paste => 'Einfügen';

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
  String get openVideoIn => 'Videos öffnen in';

  @override
  String get openAudioIn => 'Audio öffnen in';

  @override
  String get builtInPlayer => 'Integrierter Player';

  @override
  String get externalPlayer => 'Externer Player';

  @override
  String get skipBack => '10 Sekunden zurück';

  @override
  String get skipForward => '10 Sekunden vor';

  @override
  String get speed => 'Geschwindigkeit';

  @override
  String get subtitlesOff => 'Aus';

  @override
  String subtitleTrack(int number) {
    return 'Spur $number';
  }

  @override
  String get fullscreen => 'Vollbild';

  @override
  String get exitFullscreen => 'Vollbild beenden';

  @override
  String get mute => 'Stumm';

  @override
  String get unmute => 'Ton an';

  @override
  String get cannotPlay => 'Diese Datei kann nicht abgespielt werden';

  @override
  String get fileMissing => 'Die Datei ist nicht mehr da';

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
  String get engineUpToDate => 'yt-dlp ist auf dem neuesten Stand';

  @override
  String get engineVersion => 'Engine-Version';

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
  String get cookiesWarning =>
      'Experimentell. Die Datei gibt Zugriff auf deine Konten: Gib sie niemals weiter.';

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

  @override
  String sizeKb(String value) {
    return '$value KB';
  }

  @override
  String get files => 'Dateien';

  @override
  String foundOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente auf der Seite gefunden',
      one: '1 Element auf der Seite gefunden',
    );
    return '$_temp0';
  }

  @override
  String get stream => 'Stream';

  @override
  String get fileName => 'Dateiname';

  @override
  String get fileType => 'Typ';

  @override
  String get fileSize => 'Größe';

  @override
  String get unknownValue => 'Unbekannt';

  @override
  String get showInFolder => 'Im Ordner zeigen';

  @override
  String get riskyTitle => 'Diese Datei kann Programme ausführen';

  @override
  String get riskyOpen =>
      'Nagare führt keine Programme oder Skripte aus. Starte sie nur selbst, wenn du der Quelle vertraust.';

  @override
  String get riskySave =>
      'Dies ist ein Programm, Installer oder Skript. Es kann deinem Gerät schaden. Lade es nur, wenn du der Quelle vertraust.';

  @override
  String get riskyMenu => 'Programm: im Ordner zeigen';

  @override
  String get videoLink => 'Link';

  @override
  String get downloads => 'Downloads';

  @override
  String get settings => 'Einstellungen';

  @override
  String get preDownloadTitle => 'Vor dem Download';

  @override
  String get preDownloadSubtitle => 'Diesen Download einrichten';

  @override
  String get downloadType => 'Art des Downloads';

  @override
  String get formatSelection => 'Formatwahl';

  @override
  String get formatAuto => 'Automatisch';

  @override
  String get formatCustom => 'Benutzerdefiniert';

  @override
  String get preferredQuality => 'Bevorzugte Qualität';

  @override
  String get bestQuality => 'Beste';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get startDownload => 'Download starten';

  @override
  String get general => 'Allgemein';

  @override
  String get generalDesc => 'Player, yt-dlp-Version und Update';

  @override
  String get format => 'Format';

  @override
  String get formatDesc => 'Standard-Videoqualität';

  @override
  String get network => 'Netzwerk';

  @override
  String get networkDesc => 'Cookies';

  @override
  String get appearance => 'Darstellung';

  @override
  String get appearanceDesc => 'Dunkles Design, dynamische Farben, Sprache';

  @override
  String get about => 'Über die App';

  @override
  String get aboutDesc => 'Lizenz und Danksagung';

  @override
  String get dynamicColor => 'Dynamische Farben';

  @override
  String get dynamicColorDesc =>
      'Farben vom Hintergrundbild oder der Windows-Akzentfarbe';

  @override
  String get more => 'Mehr';

  @override
  String get license => 'Lizenz: GPL-3.0';

  @override
  String get sealCredit =>
      'Die Oberfläche folgt Seal von JunkFood02 (GPL-3.0).';

  @override
  String get licenses => 'Open-Source-Lizenzen';

  @override
  String get filterEmpty => 'Nichts passt zu den Filtern';

  @override
  String notificationActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien werden geladen',
      one: '$count Datei wird geladen',
    );
    return '$_temp0';
  }

  @override
  String get notificationDone => 'Download abgeschlossen';

  @override
  String get channelProgress => 'Laufende Downloads';

  @override
  String get channelResults => 'Fertige Downloads';

  @override
  String get channelPlayback => 'Wiedergabe';

  @override
  String autoSubtitle(String name) {
    return '$name (automatisch)';
  }

  @override
  String get errorDetails => 'Details';

  @override
  String get errorTimeLimit =>
      'Pausiert: Android begrenzt Downloads im Hintergrund auf 6 Stunden pro Tag. Tippe auf „Fortsetzen“.';

  @override
  String get errorNoSpace => 'Nicht genug freier Speicherplatz';

  @override
  String get errorUnsupported =>
      'Diese Seite oder dieser Link wird nicht unterstützt';

  @override
  String get errorBadCookies => 'Das ist keine cookies.txt im Netscape-Format';

  @override
  String get errorNoApp => 'Keine App kann diese Datei öffnen';

  @override
  String get errorDrm =>
      'Das Medium ist kopiergeschützt (DRM) und kann nicht geladen werden';

  @override
  String get errorAge =>
      'Altersbeschränkt. Importiere Cookies aus einem angemeldeten Browser unter Einstellungen > Netzwerk.';

  @override
  String get errorGeo => 'In deinem Land nicht verfügbar';

  @override
  String get errorLogin =>
      'Die Seite verlangt eine Anmeldung. Importiere Cookies unter Einstellungen > Netzwerk.';

  @override
  String get errorTooMany =>
      'Zu viele Anfragen. Versuche es später noch einmal.';

  @override
  String get errorForbidden =>
      'Die Seite hat die Anfrage abgelehnt. Versuche es erneut oder aktualisiere yt-dlp unter Einstellungen > Allgemein.';

  @override
  String get errorNotStarted =>
      'Der Livestream läuft noch nicht oder ist beendet';

  @override
  String get errorUnavailable =>
      'Nicht gefunden: vielleicht gelöscht oder der Link ist falsch';

  @override
  String get errorProbeTimeout =>
      'Die Seite hat 45 Sekunden lang nicht geantwortet. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get errorNetwork =>
      'Keine Verbindung zur Seite. Prüfe das Internet und versuche es erneut.';

  @override
  String get errorNoPictures => 'Unter diesem Link sind keine Bilder';

  @override
  String get errorNoMedia =>
      'Unter diesem Link wurde kein Video oder Audio gefunden';

  @override
  String get errorNothingFound =>
      'Unter diesem Link gibt es nichts herunterzuladen. Vielleicht wird die Seite nicht unterstützt.';

  @override
  String get stepMedia => 'Suche nach Video und Audio (yt-dlp)';

  @override
  String get stepPictures => 'Suche nach Bildern (gallery-dl)';

  @override
  String get stepFile => 'Prüfe, ob es eine Datei ist';

  @override
  String get stepPage => 'Durchsuche die Seite';

  @override
  String get errorUnknown => 'Etwas ist schiefgelaufen';

  @override
  String get pictureInPicture => 'Bild-in-Bild';

  @override
  String get stopPlayback => 'Wiedergabe beenden';

  @override
  String get showScrollbar => 'Bildlaufleiste anzeigen';

  @override
  String get subtitleSize => 'Untertitelgröße';

  @override
  String get sizeSmall => 'Klein';

  @override
  String get sizeMedium => 'Mittel';

  @override
  String get sizeLarge => 'Groß';

  @override
  String setupDownloading(String component, String percent) {
    return '$component wird geladen… $percent';
  }
}
