# Nagare: plan

Flutter video downloader with a built-in player. Android and Windows. No web, iOS or macOS
(Linux is not a target). App name is "Nagare" everywhere;
applicationId `app.nagare.downloader`. License GPL-3.0 (required by youtubedl-android). Distribution: GitHub Releases.
UI follows Seal (GPL-3.0, credited in About and README) with own name, icon, font and icons.

## Status

- [x] 0. Plan
- [x] 1. Skeleton
- [x] 2. Android engine (2026-12-14: YouTube, TikTok, Instagram download and play on the test phone)
- [x] A. Cleanup and look (2026-12-14: Manrope, FluentIcons, app icons; new look not yet checked on the phone)
- [x] B. UI like Seal (2026-12-14: home, sheet, settings checked on the phone; a real download and the
  downloads list with files not yet checked there)
- [x] C. Background downloads and notifications (2026-12-15: checked on the phone; Windows toasts built and
  launched, a toast itself not seen yet)
- [x] D. Windows and installer (2026-12-23: toast seen; installed, downloaded a YouTube video, uninstalled)
- [x] E. Polish and windows (2026-12-23: Windows window limits and icon checked; toast icon and the new
  Android icons and colors not yet seen on screen)
- [x] F. List and settings look (2026-12-23: checked on Windows with a real download; not yet on the phone)
- [x] G. Player (2026-12-23: video, audio, sidecar subtitles, resume, keys, external player checked on
  Windows; Android only built (debug APK), player not yet tried on the phone)
- [x] H. More sources (2026-12-23: sources, logos, chips; images and GIFs on Windows through gallery-dl, real
  Pinterest pins downloaded by a test through the engines; new UI not yet looked at in the running app, part H
  not checked on the phone)
- [x] P. Polish and delete (2026-12-24: delete from the app or with the file, OLED theme, player controls, 流 on
  home, empty states; main flows run on Windows. On the phone: download, player, delete with the file checked)
- [x] H2. Android gallery-dl (2026-12-24: image and GIF pins downloaded, viewed and opened on the phone with a
  release APK)
- [x] I. Background playback, Android subtitles, release build, errors (2026-12-24: checked on the phone with
  a release APK, lock screen controls included)
- [x] I2. Player extras (2026-12-24: gestures, double-tap seek, mini-player and picture-in-picture checked on the
  phone with a release APK; mini-player and double tap on Windows covered by tests)
- [x] J. Playlists and library tools (2026-12-24: tests; lists looked at on Windows and the phone with sample data)
- [x] UI motion and polish (2026-12-24: time left, animated mini-player and selection, line spacing, one toast
  helper, volume popup. Tests; spacing, toast, selection, volume drag and time left checked on the phone; Windows
  not run, the notification's time left only tested)
- [x] Missing files banner (2026-12-24: animated banner and row removal, toast with Undo; tests; clean up, toast and
  Undo checked on the phone with a release APK, motion itself not judged by eye; Windows not run)
- [x] Motion 2 (2026-12-24: volume popup, filter chips, list transitions, menus, dialogs, fullscreen, fixed time
  labels; tests; Android release APK looked at on the phone with screenshots (chips, sort menu, volume, fullscreen,
  delete dialog cancelled). Motion not judged by eye, removal not tried on the phone, Windows only built)
- [x] K. Release 1.0.0 (2026-12-24: full check done, see "Release 1.0.0")
- [x] List padding (2026-12-25: the last home card scrolls above the floating buttons; tests, phone and Windows
  narrow and wide checked; 1.0.0 release files rebuilt)
- [x] U. Universal downloader, 1.1.0 (2026-12-25: resolver chain, direct files, page scan; real links on Windows
  and the phone; HLS and pictures on the phone 2026-12-25; release files built and tagged v1.1.0, not
  published)

## Environment (checked 2026-12-12)

Flutter 3.50.3 stable, `flutter doctor` clean, Windows 11. Git repo initialised, no commits yet.
Material comes from `package:material_ui` (not `flutter/material.dart`), including `GlobalMaterialLocalizations`.
The first Android build prints Kotlin daemon cache errors (Flutter gradle plugin) but succeeds.
adb is not in PATH: `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`.
Test phone: Nothing Phone (2a) A142, Android 17 (SDK 37), arm64-v8a, 4 KB pages.

## Features (spec)

- Input: paste or share a link (anything yt-dlp supports). Video/audio, quality, playlists, subtitles.
- Queue: progress, pause/cancel/retry; background downloads and notifications on Android.
- Library: search, filters, sort, rename, delete, detect missing files.
- Player: resume position, speed, gestures, double-tap seek, subtitles, mini-player, background audio, PiP (Android).
- Settings: folder, default quality, cookies import, update yt-dlp, UI languages ru/en/de.

## Design

Seal's UI rebuilt in Flutter (part B replaces the library-first skeleton): same spacing, shapes and color theme.
Font: Manrope (static 400-800 in `assets/fonts`, OFL). Icons: `fluentui_system_icons` (brand logos excepted, see Stages).
Icon sources: `branding/`. Screenshots of Seal for reference: `design_ref/` (not committed).

Colors: a fixed warm palette sampled from those screenshots (`app/theme.dart`). Wallpaper colors are a switch,
off by default (the test phone's system palette is grey).

Left out of the Seal layout until the feature exists: custom commands, search and overflow menu in downloads,
playlist/subtitle toggles in the sheet, download directory and battery card in settings.
Settings are stored in drift (key-value table).
## Architecture

```
lib/
  app/        entry, router, theme, shared widgets
  core/       models, errors, utils
  engine/     download_engine.dart (interface), ytdlp/ (args, parsers, shared), android/, desktop/, fake/,
              resolver/ (link -> what can be had), direct/ (own HTTP: probe, resumable download, cookies)
  data/       drift db, repositories
  features/   home/ add_link/ library/ queue/ player/ settings/   (each: ui + providers)
  l10n/       arb files
android/app/src/main/kotlin/.../  engine/ (youtubedl-android), service/, storage/, share, pip
pigeons/     channel API; regenerate with: dart run pigeon --input pigeons/engine.dart
```

Rules: features depend on `engine/` interface and `data/` repositories, never on a concrete engine.
Files stay small (about 200 lines).

`DownloadEngine`: `init()`, `probe(url)` -> media or playlist with formats and subtitles,
`download(task)` -> stream of events (progress, stage, done, error), `cancel(id)`, `version()`, `update()`.
Pause = kill the process and keep `.part`; resume = run again (`--continue`).

The queue (order, concurrency, state) lives in Dart and is persisted in drift. After process death,
tasks that were running come back as "paused".

## Decisions

| Area | Choice |
|---|---|
| State / routing / db | flutter_riverpod 3, go_router, drift |
| Player | media_kit 1.2; one `Player` instance shared with mini-player |
| Background playback | own MediaSession + `mediaPlayback` service (not audio_service: it destroys the cached Flutter engine when its service ends without an activity, which would kill the download queue) |
| PiP, share intent, notifications | own Kotlin (small, no extra plugins) |
| Android channel | pigeon (typed calls and callbacks) |
| Background | own foreground service (`dataSync`; Android 15 caps it at 6 h per 24 h) |
| Accent color | `ColorScheme.fromImageProvider` (palette_generator is discontinued) |
| Cookies | import a Netscape `cookies.txt`, kept in app-private storage, excluded from backup |
| minSdk | 24 |

### Android engine: own Kotlin bridge, not `extractor`
1. `extractor` 1.0.0 is a single-maintainer wrapper (17 stars, no release since Feb 2026) over the same youtubedl-android 0.18.1.
2. We need control it does not give as a base: foreground service, cookies, JS-runtime flags, yt-dlp channel, output publishing.
3. The bridge is a few small Kotlin files; no third-party layer between us and yt-dlp errors.

### Android storage
yt-dlp needs real paths, so download into an app-private work dir, then publish to MediaStore
(`Movies/Nagare`, `Music/Nagare`) or a user-picked SAF folder. No `MANAGE_EXTERNAL_STORAGE`.
API 24-28 needs the legacy write permission. Chosen subtitles are embedded into the file on every platform.

### Desktop binaries
Downloaded on first run into app support dir; SHA-256 verified before first execution; arguments passed as a list
with `Process.start` (never a shell); `--` before the URL.

| Tool | Source | Checksum |
|---|---|---|
| yt-dlp (includes ejs) | yt-dlp/yt-dlp releases | `SHA2-256SUMS` |
| ffmpeg, ffprobe | yt-dlp/FFmpeg-Builds (ffmpeg.org ships no binaries) | `checksums.sha256` |
| deno | denoland/deno releases | per-asset `.sha256sum` |

Assets: `yt-dlp.exe`, `ffmpeg-master-latest-win64-gpl-shared.zip` (89 MB, half of the static one),
`deno-x86_64-pc-windows-msvc.zip` (its `.sha256sum` is a PowerShell `Get-FileHash` table).

## Windows facts (part D, checked 2026-12-23)

- Tools, work dirs, caches and cookies: `%LOCALAPPDATA%\app.nagare\Nagare` (from `CompanyName`/`ProductName`
  in `Runner.rc`); database: `%APPDATA%\app.nagare\Nagare`; finished files: `Downloads\Nagare`.
- First run downloads about 155 MB; the home screen and the sheet show progress. Settings > update replaces
  only yt-dlp. Zips are unpacked with the system `tar.exe`.
- yt-dlp.exe starts child processes, so pause and window close use `taskkill /T`. A crash can leave them running.
- One instance (mutex `app.nagare.downloader`, also `AppMutex` in the installer). VC++ runtime is bundled.
- Installer: `flutter build windows --release`, then `ISCC.exe installer.iss` (per user, no admin;
  ISCC is in `%LOCALAPPDATA%\Programs\Inno Setup 6`).
- Toast check: `ToastNotificationManager.History.GetHistory('app.nagare.downloader')` in PowerShell 5.1.

## Android engine facts (verified on the test phone 2026-12-14)

- youtubedl-android `{library,ffmpeg}:0.18.1`: Python 3.12, QuickJS 2025-04-26, FFmpeg. No fork needed.
- yt-dlp is updated on first run (2026.12.12); the zipapp carries yt-dlp-ejs 0.9.0. YouTube JS challenges
  are solved by QuickJS; the first request takes about 10 s ("Preparing").
- Native libs must be extracted: `jniLibs.useLegacyPackaging = true`.
- Kotlin adds paths, cookies and `-- url`; Dart builds the options (`engine/ytdlp/args.dart`).
- `--print` silences progress on stdout, so `--no-quiet` is needed.
- The wrapper's cancel misses child processes; `YtDlp.kill` also kills by work dir.
- Format sort: `lang,res[:N],fps,vcodec:h264,acodec:aac`; "res" is the smaller side. VP9+AAC ends up in mkv
  (Instagram), which plays.
- No curl_cffi: TikTok warns about impersonation but downloads.
- Instagram and YouTube worked without cookies. YouTube returned one transient HTTP 403 (audio stream, 1 of
  about 6 runs); Retry finished it.

## Background work and storage (part C, verified on the test phone 2026-12-15)

- One Flutter engine per process (`AppEngine.kt`), kept when the activity is destroyed. A foreground service
  (`DownloadService`, dataSync, wake + wifi lock) holds the process while Dart reports active tasks, so the Dart
  queue keeps running after the app is swiped from recents. `launchMode=singleTask`.
- The Dart queue limits concurrency (2), retries a 403 once, persists to drift (`data/`), and restores
  active tasks as paused. Partial files stay in `no_backup/work/<id>`; `discard` deletes them.
- Notifications are built in Kotlin from texts Dart sends (so they follow the in-app language):
  per-task progress (pause, cancel), done (opens the file), failed (retry), paused (resume). Resume and retry
  open the app (the service may only start from the front); pause and cancel use a broadcast receiver.
- Share intent: `ACTION_SEND text/plain`, first link is extracted in Dart (`extractLink`). Events wait in
  `Inbox` until Dart calls `ready()`.
- Windows: toasts for done/failed via `flutter_local_notifications_windows`.
- Test trick: `run-as app.nagare.downloader kill -STOP <pid of libpython yt-dlp>` freezes a download, so the
  notification buttons can be tapped.

## Window, toasts, colors (part E)

- Window limits live in `windows/runner/win32_window.cpp` (480x600 to 1280x800, no maximize).
- Toast icon: `assets/icon/app_icon.png`, its path goes into the AUMID registry key at start; the process AUMID
  is set in `main.cpp`.
- Dynamic color: Android reads Material You (`SystemColors.kt`), Windows seeds from the DWM accent color
  (`accent_color.dart`); re-read when the app resumes. The switch is still off by default.
- Pages and lists are a centered column of at most 720.
- A list under floating buttons ends with `HomeButtons.clearance` (only home has them). The shell shrinks
  `viewPadding` too: the scaffold places the buttons by it, so they sit right above the mini-player.

## Lists and cards (part F)

- `app/widgets/tile_group.dart`: the grouped tiles of settings and Downloads (outer corners 20, inner 6).
- Resolution and format come from yt-dlp before the download (`NGR|M|width|height|ext`); they are kept with
  the library entry (drift schema 2), so files downloaded earlier show none. Audio is shown as M4A.

## Player (part G)

- `features/player/`: `MediaPlayer` interface (`media_player.dart`), media_kit implementation, one instance in
  `mediaPlayerProvider`; tests override it with `test/fake_player.dart`. Controls are own widgets (no
  media_kit controls), so icons stay Fluent.
- `open_media.dart` picks built-in or external (settings `external.video`, `external.audio`).
- Resume position: settings key `position.<id>`, forgotten in the first and last 5 s (and past 95 %).
- Sidecar subtitles next to the file are loaded by mpv; the first track is switched on. Downloads do not
  fetch subtitles yet (part J).
- A phone on its side gets the overlay layout; the fullscreen button also hides the system bars.
- Leaving the player keeps playing in the mini-player (part I2).

## Background playback, subtitles, release, errors (part I, checked on the phone 2026-12-24)

- `features/player/now_playing.dart` mirrors the player into `engine/media_controls.dart` while a file is
  open; Kotlin `playback/` holds the MediaSession, notification, audio focus, noisy receiver and wake lock.
  Closing the mini-player stops it; swiping the app away stops it only when paused.
- `Video(pauseUponEnteringBackgroundMode: false)`: without it media_kit pauses a video in the background.
- Android 13+ builds the buttons from `PlaybackState` custom actions, older versions from the notification.
- Subtitles: uploaded ones plus the automatic ones of the spoken language (`parseSubtitles`).
- Release: R8 keep rules in `android/app/proguard-rules.pro` (youtubedl-android ships none). A fresh
  install was tried under a temporary `applicationIdSuffix`. Signed with the release key since 1.0.0.
- Time limit, tried with `device_config put activity_manager data_sync_fgs_timeout_duration 8000` (delete
  it afterwards): tasks pause with a reason; a refused `startForeground` no longer crashes.
- Errors: the raw text is stored; `core/utils/error_kind.dart` picks the sentence shown, the raw text is
  behind "Details".

## Gestures, mini-player, picture-in-picture (part I2)

- `features/player/playback_session.dart` owns what the one player has open (resume position, media
  controls, PiP permission); the player screen only shows it. `app/shell.dart` (a go_router ShellRoute) puts
  the mini-player under every screen but the player. Stop: the close button or deleting the file.
- `ui/video_gestures.dart`: double tap on a side jumps 10 s; on Android a vertical drag sets the window's
  brightness (left) or the system media volume (right). Brightness is given back on leaving the player.
- PiP: `engine/screen_controls.dart`, Kotlin `playback/ScreenBridge.kt`. Allowed while a video plays
  (automatic on Android 12+, `onUserLeaveHint` before); closing the small window pauses. Android 8-12 get no
  play/pause in the window unless the system shows the media session's (not tried below Android 17).

## Seeking, subtitles, small UI fixes (after I2, 2026-12-24)

- media_kit sets `hr-seek=yes`, so every absolute seek is exact. Taps and drags on the bar seek to keyframes
  (an exact seek follows on release on the desktop up to 1080p). The ±10 s skips (buttons, double tap, keys,
  media notification) are always exact (part J). Position events are ignored until mpv finishes seeking.
- Exact ±10 s on a local 90 s H.264 file, keyframe every 250 frames, median (2026-12-24): Windows 4K 402 ms,
  1080p 147 ms; phone 4K 1.9 s, 1080p 0.7 s (backwards is usually several times faster than forwards).
- Subtitles are drawn by `ui/subtitle_overlay.dart`, not media_kit: size follows the picture (floor 14 px),
  setting `subtitleSize` (small, medium, large).
- Setting `scrollbar` (default on): `app/widgets/optional_scrollbar.dart`, home and Downloads.
- `ic_notification.xml` scales the glyph to 0.72: at full size the system clipped it in the media card.
- The source line of a card is a `Row` (`SourceText`), not a `WidgetSpan`. A logo touching the card's left
  edge was not reproduced on the test phone.

## Sources (part H)

- Names and domains: `core/utils/source_name.dart` (the library stores the name). Logos and brand colors:
  `app/widgets/source_logo.dart` (`simple_icons`, CC0); a color too close to the background becomes
  `onSurface`. Rutube and Streamable have no logo there and get a globe.
- Real links through the Windows engine, no cookies (2026-12-23): YouTube, TikTok, Instagram and a Pinterest
  video pin all downloaded. Android not tried (no phone).
- gallery-dl (images, GIFs; GPL-2.0-only, so only ever a separate process): Windows only for now, setting
  `images`, off by default. `engine/image_engine.dart`, `engine/desktop/gallery_dl.dart`: the newest release
  from the codeberg.org/mikf/gallery-dl API, `gallery-dl.exe` 22 MB, checked against its `SHA256SUMS`.
- It is tried only when yt-dlp cannot read a link (image pins: "No video formats found"). At most 50 files per
  link, one library item each. Some GIF pins yt-dlp downloads itself; any picture file becomes
  `MediaKind.image` by its extension and opens in `features/viewer/`.
- Titles (`core/utils/title.dart`): a bare id, hash or symbols only becomes "uploader · Source" or
  "Source GIF", also for rows already stored. File names on disk still use yt-dlp's `%(title)s`.
- Real pins (2026-12-23, no cookies): a JPG pin, two GIF pins (one through each tool) and a 3-picture pin.
  Pinterest search results give obfuscated `e1_…` pin ids that neither tool can open.
- Android (H2): `engine/android/wheels.dart` takes the newest gallery-dl, requests, urllib3, idna, certifi and
  charset-normalizer wheels from PyPI (about 1.4 MB, SHA-256 checked) and unpacks them into app files;
  `android_gallery_dl.dart` starts them with the `libpython.so` of youtubedl-android and the wrapper's
  environment (`Python.kt`). Shared logic: `engine/gallerydl/gallery_engine.dart`. Work dirs are the yt-dlp
  ones, so discard covers both.
- Android pictures go to `Pictures/Nagare`, also those yt-dlp downloads itself. Their location is a content
  URI ending in `#.gif` (Dart tells pictures by extension; Kotlin drops the fragment, `mediaUri`). Flutter
  shows them through `app/widgets/local_image.dart`.
- Wikimedia refuses thumbnail links of unlisted widths with HTTP 400 (not a User-Agent matter):
  `core/utils/wikimedia.dart` turns them into the original file.

## Delete, theme, decoration (part P)

- `features/library/remover.dart` removes the library row, the home task, the resume position and partial files;
  with the file it first calls `PlatformActions.deleteFile` and keeps the record if that fails or is refused.
  Thumbnails are remote URLs, so there is no thumbnail file to delete.
- Windows: `engine/desktop/recycle_bin.dart` (SHFileOperationW, Recycle Bin). Android: `storage/Remover.kt`
  (MediaStore; asks through a system dialog when the app no longer owns the file). That dialog not yet seen.
- Theme setting is `AppThemeMode` (system, light, dark, oled); black overrides go on top of dynamic colors.
- `assets/fonts/ShipporiMincho-Nagare.ttf` holds only U+6D41 (2 KB, from the Google Fonts `text=` API).

## Playlists and library tools (part J)

- `PlaylistStep`: entries with checkboxes, all/none. Entries keep duration, uploader and thumbnail from
  `--flat-playlist`. Tasks carry `playlistId`/`playlistTitle` (drift schema 3).
- Home shows one `PlaylistGroup` per playlist (summary, overall progress, pause/resume/hide/delete) with a row
  per item instead of cards.
- Downloads: search (title, uploader, site), sort (kept in `librarySort`), rename. Rename changes only the title
  in the app (`renamed` column), not the file.
- Missing files: `PlatformActions.missingFiles` (Android: `Remover.missing`), checked when the library changes
  and on resume; cleanup removes the entries only. A file that cannot be checked counts as present.
- A real YouTube playlist has not been downloaded with the new screens yet.

## Equal cards and filled buttons (with part J)

- `IconButton.filled` uses `filledIconStyle`: an ambient `IconTheme` that is not identical to the default (e.g.
  after a theme change) otherwise repaints its icon white.
- Card lines sit in `FixedLines` (two for the title, one each for author and source), the bottom row is 48 high,
  the progress bar and the error are drawn over the picture. Downloads rows do the same.
- Screenshots with sample data on Windows (520 and 1280 wide) and the phone: cards and rows equal.

## Time left, motion, toasts

- `core/utils/eta.dart`: smoothed speed of the done fraction, silent for 5 s, whole steps with hysteresis.
  `features/queue/queue_eta.dart` holds one per task and per playlist (entries taken as equal in size) and drops
  an estimate after 15 s without progress. `DownloadTask.eta` lives only while running.
- Downloads lists unfinished tasks above the files (`library/ui/active_downloads.dart`).
- Transitions take their duration from `app/motion.dart` (zero when the system removes animations).
- Snackbars only through `app/widgets/toast.dart`. Text blocks of cards and rows: `app/widgets/media_text.dart`.
- Volume popup: the Slider only draws; its own gesture area covers the ends of the track.

## Motion 2

- `app/widgets/item_transitions.dart` (`AnimatedItems`) diffs a list by id: rows unfold, fold away and, in
  Downloads, slide after a change of order. Data is never held back; a removed item only leaves its picture.
  `lazy` (Downloads) animates only built rows and relies on rows of one height.
- Home cards use `app/widgets/slot_grid.dart`, so neighbours slide across the two columns.
- Menus: `AppMenuButton` in `app/widgets/menu_item.dart` (not `PopupMenuButton`). Dialogs: `showAppDialog`.
- `player_stage.dart` is one layout for windowed and fullscreen video.

## Release 1.0.0

- Git: one branch, `main`.
- Android signing: keystore outside the repo (`%USERPROFILE%\Keys\nagare`), passwords in the untracked
  `android/key.properties`; without that file a release build is signed with the debug key.
  `flutter build apk --release` (universal), plus `--split-per-abi` for arm64-v8a, armeabi-v7a and x86_64 (since
  1.1.0; 1.0.0 shipped arm64 and universal; see "Versions").
- Reading a link: 45 s limit (`probeTimeout`; it starts over while first-run tools are downloading), yt-dlp
  `--socket-timeout 15`, `cancelProbe` kills the process when the sheet is closed. About 20 s for a YouTube
  link on the test phone. The old "90 s, then the sheet closed" was not reproduced: there was no overall
  limit, and a sheet closed by the user kept probing unseen.
- Checked (2026-12-24): phone: YouTube, 3 playlist entries with the app removed from recents, player, delete
  with the file, cancel and network error of a probe. Windows release with `USERPROFILE` pointed at an empty
  folder: video, audio, player, delete, engine update button.
- Release files (outside git): `%USERPROFILE%\Nagare-release\1.0.0`. The installer was run, used and removed on
  the dev PC (2026-12-24); the release-signed arm64 APK downloads on the test phone.
- History was rewritten before the first push (a personal e-mail and a local path removed).
- README screenshots are real phone and Windows pictures (`docs/screenshots/`).
- Not done: GitHub Actions release workflow (releases are published by hand).

## Versions

- Build number in `pubspec.yaml` = Android versionCode = MAJOR*10000 + MINOR*100 + PATCH (1.1.0 = 10100;
  minor and patch below 100). The version also stands in `lib/app/version.dart` and `installer.iss`.
- All APKs of a release have the same versionCode: `android/gradle.properties` switches off Flutter's per-ABI
  offset. So any later release installs over an earlier one, and arm64 and universal replace each other.
- Above every earlier build: the published 1.0.0 APKs have 2001 (arm64) and 1001 (armeabi-v7a), local 1.0.0
  files had 1, early 1.1.0 files 2, test split builds up to 2002/4002. Published releases are on GitHub, and
  their files can differ from the local release folders.
- 1.1.0 checked (2026-12-25): phone updated over 2002 without uninstalling; installer installed, downloaded a
  video, Network cookies text seen, uninstalled.
- Before publishing: `test/version_test.dart` and `tool/check_version_codes.ps1` (release APKs: all four files,
  versionCode, package, ABIs, signing certificate).
- 1.1.0 split APKs (2026-12-25): the arm64-v8a one installed over the previous 10100 build on the phone, the list
  was kept, a YouTube download worked. armeabi-v7a and x86_64: files inspected only, never run.

## Universal downloader (1.1.0)

- `ResolverChain` asks in turn: yt-dlp (`media`), gallery-dl (`pictures`), direct file (`file`), page scan
  (`page`); 45 s each. DRM stops the chain. A failure carries every step's log for "Details".
- yt-dlp `-J` marks plain files `direct: true`; these are left to the file step. Several videos embedded in a
  generic page come as a playlist whose entries have the page as `webpage_url`; they are taken by media URL with
  the page as referer.
- `DownloadRequest.direct` goes to `FileDownloader` (Range/If-Range, retries, `meta.json`), the rest to yt-dlp
  (`RoutingEngine`). Partial files share `work/<id>`. Drift schema 4 (`referer`, `fileName`, `direct`).
- Android publishes through `publishFile` (Movies, Music, Pictures or `Download/Nagare`). Windows marks files
  with `Zone.Identifier`.
- Programs (`riskyExtensions`) are never opened: the app only offers "Show in folder", and notifications of
  them open nothing.
- Own HTTP says `Mozilla/5.0 (compatible; Nagare/1.1)` and retries a 403 once as a browser: w3.org refuses a
  fake Chrome. Dart does not fetch missing root certificates on Windows; `curl.exe` is run once on the origin.
- Checked: Windows (release build, separate profile) and the phone: mp4, pdf, zip, apk/exe warning, embedded
  video, page scan, page with nothing, DRM link, Files chip, pause and resume; phone: download in background.
- Not checked: cookies of a real signed-in site, a really full drive (the cookies
  import is marked experimental in the app and docs). A Netflix watch link gives its public trailer, not a DRM message.

- Phone, 2026-12-25: a Mux .m3u8 (480p) downloaded and played; a JPG pin and a GIF pin downloaded through the chain with "Download pictures" on, GIF opened in the viewer. Test files deleted.
- 1.1.0 files, SHA256SUMS.txt and release-notes.md: `%USERPROFILE%\Nagare-release\1.1.0` (versionCode 10100).

## Open items

- Windows regression check after the gallery-dl refactor (2026-12-24, release build, separate data folder):
  YouTube, image pin, GIF pin, viewer, delete to Recycle Bin, player, media keys all worked. Media keys act
  only while the window has focus (no system media controls on Windows).

- The test phone has "media on lock screen" switched off (`media_controls_lock_screen=0`): no app's controls
  show there until it is on.
- Audio focus loss and unplugged headphones are handled but were not exercised with a call or a headset.
- Windows: cookies import not tried in the real app (the Open dialog on the dev PC is a third-party
  replacement, which scripts should not drive).

## Risks

1. TikTok may start to require browser impersonation (curl_cffi), which 0.18.1 lacks (upstream issue #326).
2. youtubedl-android is slowly maintained. If a site breaks on the runtime: fork (upstream PR #361 is a
   starting point). Large task; decide with the user first.
3. 16 KB page-size devices: upstream issue #334 still open (the test phone uses 4 KB).

## Stages

One per session. Each ends with `flutter analyze`, tests, builds of the affected platforms, updated Status here,
a commit and test instructions.

**A. Cleanup and look.** No macos/ios/web folders or web code, Manrope, FluentIcons, app icons. Done.

**B. UI like Seal.** Source: a local checkout of Seal (read-only, never modify; may also contain the user's
desktop remake). Find UI files by search, do not read the whole repo. Home with link field and two floating
buttons, pre-download bottom sheet, downloads list with filter chips, settings pages; same spacing, shapes, color
theme. Keep own name, icon, font, FluentIcons. Credit Seal (GPL-3.0) in About and README.

**C. Background downloads and notifications.** Android foreground service, progress/done/error notifications with
actions, share intent, persistent queue and library (drift), auto-retry on HTTP 403. Windows: toast notifications.
Unit tests for queue and repository.

**D. Windows and installer.** Desktop engine: yt-dlp, ffmpeg, deno downloaded from official releases with checksum
verification; progress parsing (`--progress-template`). `installer.iss` (Inno Setup 6) producing
`Nagare-Setup.exe`. Tests for parsing and checksum verification.

**Global UI rules (all stages).** App name "Nagare". FluentIcons everywhere (`fluentui_system_icons`),
including an icon on every menu and dropdown item; the only exception is service brand logos (a brand icon
package such as `simple_icons`, each in the service's brand color). Never
`contentPadding: EdgeInsets.zero` on a ListTile; ListTile corners are always rounded.

**E. Polish and windows.**
- App icons from the user's pack (applied, folder removed; SVG copy in `branding/`).
- Windows toasts show the app icon (app icon and AUMID, Start menu shortcut in `installer.iss`).
- Window: maximum size about 1280x800, no maximize/fullscreen, sensible minimum.
- Thumbnails and cards do not grow with the window: capped width, responsive grid or centered column.
- Dynamic color from the system (Android 12+ wallpaper, Windows accent), app palette as fallback.
- Replace every non-Fluent icon.

**F. List and settings look.** Done (`design_ref/list_style.png` was not there; built from this text).
- Downloads list: full-width items in a rounded group container with tight gaps, label plus supporting text,
  value on the right (the user's reference screenshot). Prettier tiles.
- Settings: the same grouped rounded tiles, section headers, icons.
- Home download card: duration, file size, resolution/format, source, play button that opens the player.

**G. Player.** Done.
- Built-in media_kit player: seek, play/pause, speed, subtitles when present, audio view with cover art,
  fullscreen limited to the window, keyboard shortcuts on Windows, resume position. Opened from home and
  Downloads.
- Settings "Open video in: built-in / external player" and the same for audio; default built-in.

**H. More sources.**
- Everything yt-dlp supports; source recognised from the URL and shown with brand logo and color (YouTube,
  TikTok, Instagram, Pinterest, X, Facebook, Reddit, Twitch, Vimeo, SoundCloud and so on).
- Pinterest pins, images, GIFs: yt-dlp covers video pins only. Evaluate gallery-dl for images and GIFs on
  Windows and Android, tell the user what is realistic before building, keep it optional.
- Source filter chips with logos in Downloads.

**H2. Android gallery-dl.** The same optional setting on Android: download the packages when switched on
(SHA-256), run them with youtubedl-android's Python as a separate process, `ImageEngine` for Android, publish
to `Pictures/Nagare`. Done only after real image and GIF pins work on a real phone.

**I. Player extras.** Gestures, double-tap seek, expand/mini-player, audio_service (background audio), PiP.

**J. Playlists, subtitles, library tools.** Playlists, Android subtitles, search/sort/rename/delete,
missing-file check.

**K. Release.** Settings complete, ru/en/de, readable error mapping, signing, split-per-ABI APKs, GitHub Actions
release workflow, README with licenses and source links. (Strings go through l10n from stage 1.)
## Open questions

- Android applicationId: `app.nagare.downloader` (decided).
- None.
