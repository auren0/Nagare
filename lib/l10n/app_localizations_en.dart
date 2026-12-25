// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String playlistSelected(int selected, int total) {
    return '$selected of $total selected';
  }

  @override
  String get selectNone => 'Select none';

  @override
  String downloadCount(int count) {
    return 'Download ($count)';
  }

  @override
  String playlistDone(int done, int total) {
    return '$done of $total done';
  }

  @override
  String playlistFailed(int count) {
    return '$count failed';
  }

  @override
  String get pauseAll => 'Pause all';

  @override
  String get resumeAll => 'Resume all';

  @override
  String get showItems => 'Show items';

  @override
  String get hideItems => 'Hide items';

  @override
  String get search => 'Search';

  @override
  String get clearSearch => 'Clear';

  @override
  String get sort => 'Sort';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortName => 'By name';

  @override
  String get sortSize => 'Largest first';

  @override
  String get rename => 'Rename';

  @override
  String get titleLabel => 'Title';

  @override
  String missingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files are missing',
      one: '$count file is missing',
    );
    return '$_temp0';
  }

  @override
  String get cleanUp => 'Clean up';

  @override
  String removedMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed $count missing entries',
      one: 'Removed $count missing entry',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Undo';

  @override
  String get deleteOneTitle => 'Delete?';

  @override
  String get remove => 'Remove';

  @override
  String get themeOled => 'OLED (pure black)';

  @override
  String get fontsCredit => 'Fonts';

  @override
  String get delete => 'Delete';

  @override
  String get removeFromList => 'Remove from the list only';

  @override
  String get removeFromListDesc => 'The file stays on the device';

  @override
  String get deleteFile => 'Delete the file too';

  @override
  String get deleteFileDesc => 'The file is removed from the device';

  @override
  String get deleteFileRecycle => 'The file goes to the Recycle Bin';

  @override
  String get deleteUnfinished => 'Delete download';

  @override
  String get deleteUnfinishedDesc => 'Stops it and removes partial files';

  @override
  String get select => 'Select';

  @override
  String get selectAll => 'Select all';

  @override
  String get volume => 'Volume';

  @override
  String get homeHint => 'Paste a link to download video, audio or a file';

  @override
  String deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete $count items?',
      one: 'Delete $count item?',
    );
    return '$_temp0';
  }

  @override
  String selected(int count) {
    return '$count selected';
  }

  @override
  String deleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Could not delete $count files',
      one: 'Could not delete $count file',
    );
    return '$_temp0';
  }

  @override
  String get etaUnderMinute => 'less than a minute left';

  @override
  String etaMinutes(int count) {
    return 'about $count min left';
  }

  @override
  String etaHours(int hours, int minutes) {
    return 'about $hours h $minutes min left';
  }

  @override
  String get clipboardEmpty => 'Clipboard is empty';

  @override
  String get noLinkInClipboard => 'No link in clipboard';

  @override
  String get closeMessage => 'Close';

  @override
  String get hideCard => 'Hide from home';

  @override
  String get images => 'Images';

  @override
  String get imagesAndGifs => 'Images and GIFs';

  @override
  String get imagesSwitch => 'Download pictures';

  @override
  String imagesDescription(String size) {
    return 'Pinterest and other picture links. Downloads gallery-dl ($size).';
  }

  @override
  String get updateGalleryDl => 'Update gallery-dl';

  @override
  String get imagesHint =>
      'For pictures, turn on \"Images and GIFs\" in Settings > General.';

  @override
  String get galleryCredit =>
      'Downloads pictures. By Mike Fährmann, run as a separate program.';

  @override
  String get viewImage => 'View';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get play => 'Play';

  @override
  String get appSection => 'App';

  @override
  String get engine => 'Download engine';

  @override
  String get paste => 'Paste';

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
  String get openVideoIn => 'Open video in';

  @override
  String get openAudioIn => 'Open audio in';

  @override
  String get builtInPlayer => 'Built-in player';

  @override
  String get externalPlayer => 'External player';

  @override
  String get skipBack => 'Back 10 seconds';

  @override
  String get skipForward => 'Forward 10 seconds';

  @override
  String get speed => 'Speed';

  @override
  String get subtitlesOff => 'Off';

  @override
  String subtitleTrack(int number) {
    return 'Track $number';
  }

  @override
  String get fullscreen => 'Fullscreen';

  @override
  String get exitFullscreen => 'Exit fullscreen';

  @override
  String get mute => 'Mute';

  @override
  String get unmute => 'Unmute';

  @override
  String get cannotPlay => 'This file cannot be played';

  @override
  String get fileMissing => 'The file no longer exists';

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
  String get engineUpToDate => 'yt-dlp is up to date';

  @override
  String get engineVersion => 'Engine version';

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
  String get cookiesWarning =>
      'Experimental. The file gives access to your accounts: never share it.';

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

  @override
  String sizeKb(String value) {
    return '$value KB';
  }

  @override
  String get files => 'Files';

  @override
  String foundOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items found on the page',
      one: '1 item found on the page',
    );
    return '$_temp0';
  }

  @override
  String get stream => 'Stream';

  @override
  String get fileName => 'File name';

  @override
  String get fileType => 'Type';

  @override
  String get fileSize => 'Size';

  @override
  String get unknownValue => 'Unknown';

  @override
  String get showInFolder => 'Show in folder';

  @override
  String get riskyTitle => 'This file can run programs';

  @override
  String get riskyOpen =>
      'Nagare does not run programs or scripts. Run it yourself only if you trust where it came from.';

  @override
  String get riskySave =>
      'This is a program, installer or script. It can harm your device. Download it only if you trust the source.';

  @override
  String get riskyMenu => 'Runs programs: show in folder';

  @override
  String get videoLink => 'Link';

  @override
  String get downloads => 'Downloads';

  @override
  String get settings => 'Settings';

  @override
  String get preDownloadTitle => 'Before download';

  @override
  String get preDownloadSubtitle => 'Set up this download';

  @override
  String get downloadType => 'Download type';

  @override
  String get formatSelection => 'Format selection';

  @override
  String get formatAuto => 'Automatic';

  @override
  String get formatCustom => 'Custom';

  @override
  String get preferredQuality => 'Preferred quality';

  @override
  String get bestQuality => 'Best';

  @override
  String get cancel => 'Cancel';

  @override
  String get startDownload => 'Start download';

  @override
  String get general => 'General';

  @override
  String get generalDesc => 'Player, yt-dlp version and update';

  @override
  String get format => 'Format';

  @override
  String get formatDesc => 'Default video quality';

  @override
  String get network => 'Network';

  @override
  String get networkDesc => 'Cookies';

  @override
  String get appearance => 'Look and language';

  @override
  String get appearanceDesc => 'Dark theme, dynamic color, language';

  @override
  String get about => 'About';

  @override
  String get aboutDesc => 'License and credits';

  @override
  String get dynamicColor => 'Dynamic color';

  @override
  String get dynamicColorDesc => 'Use the wallpaper or Windows accent color';

  @override
  String get more => 'More';

  @override
  String get license => 'License: GPL-3.0';

  @override
  String get sealCredit =>
      'The interface follows Seal by JunkFood02 (GPL-3.0).';

  @override
  String get licenses => 'Open source licenses';

  @override
  String get filterEmpty => 'Nothing matches the filters';

  @override
  String notificationActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count files',
      one: 'Downloading $count file',
    );
    return '$_temp0';
  }

  @override
  String get notificationDone => 'Download complete';

  @override
  String get channelProgress => 'Active downloads';

  @override
  String get channelResults => 'Finished downloads';

  @override
  String get channelPlayback => 'Playback';

  @override
  String autoSubtitle(String name) {
    return '$name (auto)';
  }

  @override
  String get errorDetails => 'Details';

  @override
  String get errorTimeLimit =>
      'Paused: Android limits background downloads to 6 hours a day. Tap Resume to continue.';

  @override
  String get errorNoSpace => 'Not enough free space on the device';

  @override
  String get errorUnsupported => 'This site or link is not supported';

  @override
  String get errorBadCookies =>
      'This is not a cookies.txt file in Netscape format';

  @override
  String get errorNoApp => 'No app can open this file';

  @override
  String get errorDrm =>
      'The media is copy-protected (DRM) and cannot be downloaded';

  @override
  String get errorAge =>
      'Age-restricted. Import cookies from a signed-in browser in Settings > Network.';

  @override
  String get errorGeo => 'Not available in your country';

  @override
  String get errorLogin =>
      'The site asks to sign in. Import cookies in Settings > Network.';

  @override
  String get errorTooMany => 'Too many requests. Try again later.';

  @override
  String get errorForbidden =>
      'The site refused the request. Try again, or update yt-dlp in Settings > General.';

  @override
  String get errorNotStarted => 'The stream is not live yet or has ended';

  @override
  String get errorUnavailable =>
      'Not found: it may have been removed or the link is wrong';

  @override
  String get errorProbeTimeout =>
      'The site did not answer in 45 seconds. Check the connection and try again.';

  @override
  String get errorNetwork =>
      'No connection to the site. Check the internet and try again.';

  @override
  String get errorNoPictures => 'No pictures at this link';

  @override
  String get errorNoMedia => 'No video or audio found at this link';

  @override
  String get errorNothingFound =>
      'Nothing to download was found at this link. The site may not be supported.';

  @override
  String get stepMedia => 'Looking for video and audio (yt-dlp)';

  @override
  String get stepPictures => 'Looking for pictures (gallery-dl)';

  @override
  String get stepFile => 'Checking for a file';

  @override
  String get stepPage => 'Scanning the page';

  @override
  String get errorUnknown => 'Something went wrong';

  @override
  String get pictureInPicture => 'Picture-in-picture';

  @override
  String get stopPlayback => 'Stop playback';

  @override
  String get showScrollbar => 'Show scrollbar';

  @override
  String get subtitleSize => 'Subtitle size';

  @override
  String get sizeSmall => 'Small';

  @override
  String get sizeMedium => 'Medium';

  @override
  String get sizeLarge => 'Large';

  @override
  String setupDownloading(String component, String percent) {
    return 'Downloading $component… $percent';
  }
}
