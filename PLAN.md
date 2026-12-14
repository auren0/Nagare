# Nagare: plan

Flutter video downloader with a built-in player. Android first, then Windows and Linux. No iOS, no web.
License GPL-3.0 (required by youtubedl-android). Distribution: GitHub Releases. No Seal code or assets.

## Status

- [x] 0. Plan
- [x] 1. Skeleton (analyze + 6 widget tests pass; Windows and Android debug builds; rechecked incl. APK build 2026-12-12; not yet run on a phone)
- [x] 2. Android engine (2026-12-14: YouTube, TikTok, Instagram download and play on the test phone)
- [ ] 3. Queue, library, persistence, share, notifications (next)
- [ ] 4. Player
- [ ] 5. Desktop engine and layout
- [ ] 6. Settings, l10n, errors, release

## Environment (checked 2026-12-12)

Flutter 3.50.3 stable, `flutter doctor` clean, Windows 11. Git repo initialised, no commits yet.
Material comes from `package:material_ui` (not `flutter/material.dart`), including `GlobalMaterialLocalizations`.
The first Android build prints Kotlin daemon cache errors (Flutter gradle plugin) but succeeds.
adb is not in PATH: `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`.
Test phone: Nothing Phone (2a) A142, Android 17 (SDK 37), arm64-v8a, 4 KB pages.
Linux builds need WSL or GitHub Actions.

## Features (spec)

- Input: paste or share a link (anything yt-dlp supports). Video/audio, quality, playlists, subtitles.
- Queue: progress, pause/cancel/retry; background downloads and notifications on Android.
- Library: search, filters, sort, rename, delete, detect missing files.
- Player: resume position, speed, gestures, double-tap seek, subtitles, mini-player, background audio, PiP (Android).
- Settings: folder, default quality, cookies import, update yt-dlp, UI languages ru/en/de.

## Design

Original. Library-first home with large thumbnails; "add link" bar at the bottom; download progress fills the
thumbnail; player expands from the card and collapses to a mini-player; accent color from the thumbnail;
dark and light themes; adaptive desktop layout (navigation rail, grid, docked mini-player).

## Architecture

```
lib/
  app/        entry, router, theme, shell
  core/       models, errors, utils
  engine/     download_engine.dart (interface), ytdlp/ (args, parsers, shared), android/, desktop/, fake/
  data/       drift db, repositories
  features/   add_link/ library/ queue/ player/ settings/ debug/   (each: ui + providers)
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
| Player | media_kit 1.2 + audio_service (background audio); one `Player` instance shared with mini-player |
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
API 24-28 needs the legacy write permission. Subtitles are embedded on Android, sidecar files on desktop.

### Desktop binaries
Downloaded on first run into app support dir; SHA-256 verified before first execution; arguments passed as a list
with `Process.start` (never a shell); `--` before the URL.

| Tool | Source | Checksum |
|---|---|---|
| yt-dlp (includes ejs) | yt-dlp/yt-dlp releases | `SHA2-256SUMS` |
| ffmpeg, ffprobe | yt-dlp/FFmpeg-Builds (ffmpeg.org ships no binaries) | `checksums.sha256` |
| deno | denoland/deno releases | per-asset `.sha256sum` |

Verify exact asset names at stage 5.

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

## Open for stage 3

- Automatic retry once on a transient 403.
- Downloads are tied to the activity, no foreground service: they die with the app.
- Queue and library are in memory; `YtDlp.ensureReady` deletes all partial files at process start,
  change that when the queue is persisted. Removing a task leaves its partial files until then.
- Subtitles are not offered on Android yet (`parseProbe` returns none).
- Release build (R8) not checked on a device.

## Risks

1. TikTok may start to require browser impersonation (curl_cffi), which 0.18.1 lacks (upstream issue #326).
2. youtubedl-android is slowly maintained. If a site breaks on the runtime: fork (upstream PR #361 is a
   starting point). Large task; decide with the user first.
3. 16 KB page-size devices: upstream issue #334 still open (the test phone uses 4 KB).

## Stages

One per session. Each ends with `flutter analyze`, tests, updated Status here, and test instructions.

**1. Skeleton.** `git init`, `flutter create` (android, windows, linux), GPL-3.0 LICENSE, theme (dark/light),
router and adaptive shell, models, `DownloadEngine` + fake implementation, screens with fake data
(library, add-link sheet, queue, player stub, settings).
Done: runs on Windows and Android; widget tests for shell and library.

**2. Android engine.** pigeon API, Kotlin bridge, init/update yt-dlp, probe, download, cancel, publish file,
minimal cookies import, a debug screen. Order: verify YouTube + JS runtime first, then TikTok, Instagram.
Done: one link from each downloads on a real phone. Stop and report if a runtime limit blocks this.

**3. Queue and library.** drift schema, queue manager, foreground service, notifications, share intent,
playlists, subtitles, search/filter/sort/rename/delete, missing-file check. Unit tests for queue and repository.

**4. Player.** media_kit, resume, speed, gestures, double-tap seek, subtitles, expand/mini-player,
audio_service, PiP.

**5. Desktop.** binary manager with checksums, `DesktopEngine`, progress parsing (`--progress-template`),
desktop layout, keyboard shortcuts. Tests for parsing and checksum verification.

**6. Release.** settings screen complete, ru/en/de, readable error mapping, signing, split-per-ABI APKs,
Windows zip, Linux archive, GitHub Actions release workflow, README with licenses and source links.
(Strings go through l10n from stage 1.)

## Open questions

- Android applicationId: `app.nagare.downloader` (decided).
- None.
