import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @playlistSelected.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} selected'**
  String playlistSelected(int selected, int total);

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get selectNone;

  /// No description provided for @downloadCount.
  ///
  /// In en, this message translates to:
  /// **'Download ({count})'**
  String downloadCount(int count);

  /// No description provided for @playlistDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String playlistDone(int done, int total);

  /// No description provided for @playlistFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String playlistFailed(int count);

  /// No description provided for @pauseAll.
  ///
  /// In en, this message translates to:
  /// **'Pause all'**
  String get pauseAll;

  /// No description provided for @resumeAll.
  ///
  /// In en, this message translates to:
  /// **'Resume all'**
  String get resumeAll;

  /// No description provided for @showItems.
  ///
  /// In en, this message translates to:
  /// **'Show items'**
  String get showItems;

  /// No description provided for @hideItems.
  ///
  /// In en, this message translates to:
  /// **'Hide items'**
  String get hideItems;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSearch;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'By name'**
  String get sortName;

  /// No description provided for @sortSize.
  ///
  /// In en, this message translates to:
  /// **'Largest first'**
  String get sortSize;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @missingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} file is missing} other{{count} files are missing}}'**
  String missingCount(int count);

  /// No description provided for @cleanUp.
  ///
  /// In en, this message translates to:
  /// **'Clean up'**
  String get cleanUp;

  /// No description provided for @removedMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Removed {count} missing entry} other{Removed {count} missing entries}}'**
  String removedMissing(int count);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @deleteOneTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete?'**
  String get deleteOneTitle;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @themeOled.
  ///
  /// In en, this message translates to:
  /// **'OLED (pure black)'**
  String get themeOled;

  /// No description provided for @fontsCredit.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get fontsCredit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @removeFromList.
  ///
  /// In en, this message translates to:
  /// **'Remove from the list only'**
  String get removeFromList;

  /// No description provided for @removeFromListDesc.
  ///
  /// In en, this message translates to:
  /// **'The file stays on the device'**
  String get removeFromListDesc;

  /// No description provided for @deleteFile.
  ///
  /// In en, this message translates to:
  /// **'Delete the file too'**
  String get deleteFile;

  /// No description provided for @deleteFileDesc.
  ///
  /// In en, this message translates to:
  /// **'The file is removed from the device'**
  String get deleteFileDesc;

  /// No description provided for @deleteFileRecycle.
  ///
  /// In en, this message translates to:
  /// **'The file goes to the Recycle Bin'**
  String get deleteFileRecycle;

  /// No description provided for @deleteUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Delete download'**
  String get deleteUnfinished;

  /// No description provided for @deleteUnfinishedDesc.
  ///
  /// In en, this message translates to:
  /// **'Stops it and removes partial files'**
  String get deleteUnfinishedDesc;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @homeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a link to download video, audio or a file'**
  String get homeHint;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Delete {count} item?} other{Delete {count} items?}}'**
  String deleteTitle(int count);

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selected(int count);

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Could not delete {count} file} other{Could not delete {count} files}}'**
  String deleteFailed(int count);

  /// No description provided for @etaUnderMinute.
  ///
  /// In en, this message translates to:
  /// **'less than a minute left'**
  String get etaUnderMinute;

  /// No description provided for @etaMinutes.
  ///
  /// In en, this message translates to:
  /// **'about {count} min left'**
  String etaMinutes(int count);

  /// No description provided for @etaHours.
  ///
  /// In en, this message translates to:
  /// **'about {hours} h {minutes} min left'**
  String etaHours(int hours, int minutes);

  /// No description provided for @clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty'**
  String get clipboardEmpty;

  /// No description provided for @noLinkInClipboard.
  ///
  /// In en, this message translates to:
  /// **'No link in clipboard'**
  String get noLinkInClipboard;

  /// No description provided for @closeMessage.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeMessage;

  /// No description provided for @hideCard.
  ///
  /// In en, this message translates to:
  /// **'Hide from home'**
  String get hideCard;

  /// No description provided for @images.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get images;

  /// No description provided for @imagesAndGifs.
  ///
  /// In en, this message translates to:
  /// **'Images and GIFs'**
  String get imagesAndGifs;

  /// No description provided for @imagesSwitch.
  ///
  /// In en, this message translates to:
  /// **'Download pictures'**
  String get imagesSwitch;

  /// No description provided for @imagesDescription.
  ///
  /// In en, this message translates to:
  /// **'Pinterest and other picture links. Downloads gallery-dl ({size}).'**
  String imagesDescription(String size);

  /// No description provided for @updateGalleryDl.
  ///
  /// In en, this message translates to:
  /// **'Update gallery-dl'**
  String get updateGalleryDl;

  /// No description provided for @imagesHint.
  ///
  /// In en, this message translates to:
  /// **'For pictures, turn on \"Images and GIFs\" in Settings > General.'**
  String get imagesHint;

  /// No description provided for @galleryCredit.
  ///
  /// In en, this message translates to:
  /// **'Downloads pictures. By Mike Fährmann, run as a separate program.'**
  String get galleryCredit;

  /// No description provided for @viewImage.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewImage;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @appSection.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get appSection;

  /// No description provided for @engine.
  ///
  /// In en, this message translates to:
  /// **'Download engine'**
  String get engine;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get preparing;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @subtitles.
  ///
  /// In en, this message translates to:
  /// **'Subtitles'**
  String get subtitles;

  /// No description provided for @invalidLink.
  ///
  /// In en, this message translates to:
  /// **'Enter a link that starts with http:// or https://'**
  String get invalidLink;

  /// No description provided for @probeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read this link'**
  String get probeFailed;

  /// No description provided for @playlistCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} item} other{{count} items}}'**
  String playlistCount(int count);

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get libraryEmpty;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get statusQueued;

  /// No description provided for @statusRunning.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get statusRunning;

  /// No description provided for @statusProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get statusProcessing;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @openVideoIn.
  ///
  /// In en, this message translates to:
  /// **'Open video in'**
  String get openVideoIn;

  /// No description provided for @openAudioIn.
  ///
  /// In en, this message translates to:
  /// **'Open audio in'**
  String get openAudioIn;

  /// No description provided for @builtInPlayer.
  ///
  /// In en, this message translates to:
  /// **'Built-in player'**
  String get builtInPlayer;

  /// No description provided for @externalPlayer.
  ///
  /// In en, this message translates to:
  /// **'External player'**
  String get externalPlayer;

  /// No description provided for @skipBack.
  ///
  /// In en, this message translates to:
  /// **'Back 10 seconds'**
  String get skipBack;

  /// No description provided for @skipForward.
  ///
  /// In en, this message translates to:
  /// **'Forward 10 seconds'**
  String get skipForward;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @subtitlesOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get subtitlesOff;

  /// No description provided for @subtitleTrack.
  ///
  /// In en, this message translates to:
  /// **'Track {number}'**
  String subtitleTrack(int number);

  /// No description provided for @fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get fullscreen;

  /// No description provided for @exitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit fullscreen'**
  String get exitFullscreen;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @cannotPlay.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be played'**
  String get cannotPlay;

  /// No description provided for @fileMissing.
  ///
  /// In en, this message translates to:
  /// **'The file no longer exists'**
  String get fileMissing;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'File not found'**
  String get notFound;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @engineUpToDate.
  ///
  /// In en, this message translates to:
  /// **'yt-dlp is up to date'**
  String get engineUpToDate;

  /// No description provided for @engineVersion.
  ///
  /// In en, this message translates to:
  /// **'Engine version'**
  String get engineVersion;

  /// No description provided for @updateEngine.
  ///
  /// In en, this message translates to:
  /// **'Update yt-dlp'**
  String get updateEngine;

  /// No description provided for @cookies.
  ///
  /// In en, this message translates to:
  /// **'Cookies'**
  String get cookies;

  /// No description provided for @cookiesImported.
  ///
  /// In en, this message translates to:
  /// **'cookies.txt imported'**
  String get cookiesImported;

  /// No description provided for @cookiesMissing.
  ///
  /// In en, this message translates to:
  /// **'No cookies'**
  String get cookiesMissing;

  /// No description provided for @cookiesImport.
  ///
  /// In en, this message translates to:
  /// **'Import cookies.txt'**
  String get cookiesImport;

  /// No description provided for @cookiesWarning.
  ///
  /// In en, this message translates to:
  /// **'Experimental. The file gives access to your accounts: never share it.'**
  String get cookiesWarning;

  /// No description provided for @openFile.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openFile;

  /// No description provided for @sizeMb.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String sizeMb(String value);

  /// No description provided for @sizeGb.
  ///
  /// In en, this message translates to:
  /// **'{value} GB'**
  String sizeGb(String value);

  /// No description provided for @sizeKb.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String sizeKb(String value);

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @foundOnPage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item found on the page} other{{count} items found on the page}}'**
  String foundOnPage(int count);

  /// No description provided for @stream.
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get stream;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get fileName;

  /// No description provided for @fileType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fileType;

  /// No description provided for @fileSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get fileSize;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownValue;

  /// No description provided for @showInFolder.
  ///
  /// In en, this message translates to:
  /// **'Show in folder'**
  String get showInFolder;

  /// No description provided for @riskyTitle.
  ///
  /// In en, this message translates to:
  /// **'This file can run programs'**
  String get riskyTitle;

  /// No description provided for @riskyOpen.
  ///
  /// In en, this message translates to:
  /// **'Nagare does not run programs or scripts. Run it yourself only if you trust where it came from.'**
  String get riskyOpen;

  /// No description provided for @riskySave.
  ///
  /// In en, this message translates to:
  /// **'This is a program, installer or script. It can harm your device. Download it only if you trust the source.'**
  String get riskySave;

  /// No description provided for @riskyMenu.
  ///
  /// In en, this message translates to:
  /// **'Runs programs: show in folder'**
  String get riskyMenu;

  /// No description provided for @videoLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get videoLink;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @preDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Before download'**
  String get preDownloadTitle;

  /// No description provided for @preDownloadSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up this download'**
  String get preDownloadSubtitle;

  /// No description provided for @downloadType.
  ///
  /// In en, this message translates to:
  /// **'Download type'**
  String get downloadType;

  /// No description provided for @formatSelection.
  ///
  /// In en, this message translates to:
  /// **'Format selection'**
  String get formatSelection;

  /// No description provided for @formatAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get formatAuto;

  /// No description provided for @formatCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get formatCustom;

  /// No description provided for @preferredQuality.
  ///
  /// In en, this message translates to:
  /// **'Preferred quality'**
  String get preferredQuality;

  /// No description provided for @bestQuality.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get bestQuality;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @startDownload.
  ///
  /// In en, this message translates to:
  /// **'Start download'**
  String get startDownload;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @generalDesc.
  ///
  /// In en, this message translates to:
  /// **'Player, yt-dlp version and update'**
  String get generalDesc;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @formatDesc.
  ///
  /// In en, this message translates to:
  /// **'Default video quality'**
  String get formatDesc;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @networkDesc.
  ///
  /// In en, this message translates to:
  /// **'Cookies'**
  String get networkDesc;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Look and language'**
  String get appearance;

  /// No description provided for @appearanceDesc.
  ///
  /// In en, this message translates to:
  /// **'Dark theme, dynamic color, language'**
  String get appearanceDesc;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutDesc.
  ///
  /// In en, this message translates to:
  /// **'License and credits'**
  String get aboutDesc;

  /// No description provided for @dynamicColor.
  ///
  /// In en, this message translates to:
  /// **'Dynamic color'**
  String get dynamicColor;

  /// No description provided for @dynamicColorDesc.
  ///
  /// In en, this message translates to:
  /// **'Use the wallpaper or Windows accent color'**
  String get dynamicColorDesc;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License: GPL-3.0'**
  String get license;

  /// No description provided for @sealCredit.
  ///
  /// In en, this message translates to:
  /// **'The interface follows Seal by JunkFood02 (GPL-3.0).'**
  String get sealCredit;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get licenses;

  /// No description provided for @filterEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches the filters'**
  String get filterEmpty;

  /// No description provided for @notificationActive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Downloading {count} file} other{Downloading {count} files}}'**
  String notificationActive(int count);

  /// No description provided for @notificationDone.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get notificationDone;

  /// No description provided for @channelProgress.
  ///
  /// In en, this message translates to:
  /// **'Active downloads'**
  String get channelProgress;

  /// No description provided for @channelResults.
  ///
  /// In en, this message translates to:
  /// **'Finished downloads'**
  String get channelResults;

  /// No description provided for @channelPlayback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get channelPlayback;

  /// No description provided for @autoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{name} (auto)'**
  String autoSubtitle(String name);

  /// No description provided for @errorDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get errorDetails;

  /// No description provided for @errorTimeLimit.
  ///
  /// In en, this message translates to:
  /// **'Paused: Android limits background downloads to 6 hours a day. Tap Resume to continue.'**
  String get errorTimeLimit;

  /// No description provided for @errorNoSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space on the device'**
  String get errorNoSpace;

  /// No description provided for @errorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This site or link is not supported'**
  String get errorUnsupported;

  /// No description provided for @errorBadCookies.
  ///
  /// In en, this message translates to:
  /// **'This is not a cookies.txt file in Netscape format'**
  String get errorBadCookies;

  /// No description provided for @errorNoApp.
  ///
  /// In en, this message translates to:
  /// **'No app can open this file'**
  String get errorNoApp;

  /// No description provided for @errorDrm.
  ///
  /// In en, this message translates to:
  /// **'The media is copy-protected (DRM) and cannot be downloaded'**
  String get errorDrm;

  /// No description provided for @errorAge.
  ///
  /// In en, this message translates to:
  /// **'Age-restricted. Import cookies from a signed-in browser in Settings > Network.'**
  String get errorAge;

  /// No description provided for @errorGeo.
  ///
  /// In en, this message translates to:
  /// **'Not available in your country'**
  String get errorGeo;

  /// No description provided for @errorLogin.
  ///
  /// In en, this message translates to:
  /// **'The site asks to sign in. Import cookies in Settings > Network.'**
  String get errorLogin;

  /// No description provided for @errorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Try again later.'**
  String get errorTooMany;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'The site refused the request. Try again, or update yt-dlp in Settings > General.'**
  String get errorForbidden;

  /// No description provided for @errorNotStarted.
  ///
  /// In en, this message translates to:
  /// **'The stream is not live yet or has ended'**
  String get errorNotStarted;

  /// No description provided for @errorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not found: it may have been removed or the link is wrong'**
  String get errorUnavailable;

  /// No description provided for @errorProbeTimeout.
  ///
  /// In en, this message translates to:
  /// **'The site did not answer in 45 seconds. Check the connection and try again.'**
  String get errorProbeTimeout;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to the site. Check the internet and try again.'**
  String get errorNetwork;

  /// No description provided for @errorNoPictures.
  ///
  /// In en, this message translates to:
  /// **'No pictures at this link'**
  String get errorNoPictures;

  /// No description provided for @errorNoMedia.
  ///
  /// In en, this message translates to:
  /// **'No video or audio found at this link'**
  String get errorNoMedia;

  /// No description provided for @errorNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing to download was found at this link. The site may not be supported.'**
  String get errorNothingFound;

  /// No description provided for @stepMedia.
  ///
  /// In en, this message translates to:
  /// **'Looking for video and audio (yt-dlp)'**
  String get stepMedia;

  /// No description provided for @stepPictures.
  ///
  /// In en, this message translates to:
  /// **'Looking for pictures (gallery-dl)'**
  String get stepPictures;

  /// No description provided for @stepFile.
  ///
  /// In en, this message translates to:
  /// **'Checking for a file'**
  String get stepFile;

  /// No description provided for @stepPage.
  ///
  /// In en, this message translates to:
  /// **'Scanning the page'**
  String get stepPage;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorUnknown;

  /// No description provided for @pictureInPicture.
  ///
  /// In en, this message translates to:
  /// **'Picture-in-picture'**
  String get pictureInPicture;

  /// No description provided for @stopPlayback.
  ///
  /// In en, this message translates to:
  /// **'Stop playback'**
  String get stopPlayback;

  /// No description provided for @showScrollbar.
  ///
  /// In en, this message translates to:
  /// **'Show scrollbar'**
  String get showScrollbar;

  /// No description provided for @subtitleSize.
  ///
  /// In en, this message translates to:
  /// **'Subtitle size'**
  String get subtitleSize;

  /// No description provided for @sizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get sizeSmall;

  /// No description provided for @sizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get sizeMedium;

  /// No description provided for @sizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get sizeLarge;

  /// No description provided for @setupDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {component}… {percent}'**
  String setupDownloading(String component, String percent);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
