<p align="center">
  <img src="docs/assets/icon-rounded.png" width="128" alt="Nagare icon">
</p>

<h1 align="center">Nagare (流れ)</h1>

<p align="center">A video downloader with a built-in player for Android and Windows.</p>

<p align="center"><b>English</b> | <a href="README.ru.md">Русский</a></p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20Windows-lightgrey" alt="Platform: Android | Windows">
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter" alt="Flutter 3.50">
  <a href="https://github.com/auren0/Nagare/releases/latest"><img src="https://img.shields.io/github/v/release/auren0/Nagare" alt="Latest release"></a>
  <a href="https://github.com/auren0/Nagare/stargazers"><img src="https://img.shields.io/github/stars/auren0/Nagare" alt="Stars"></a>
</p>

---

Nagare downloads video, audio and pictures from links and plays them in the same app. It is a Flutter interface over [yt-dlp](https://github.com/yt-dlp/yt-dlp), modelled on [Seal](https://github.com/JunkFood02/Seal).

## Features

**Downloading**

- YouTube, TikTok, Instagram, Pinterest and the other [sites yt-dlp supports](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md)
- Video or audio, quality choice, subtitles embedded into the file
- Playlists: pick the entries, follow overall progress, pause or resume all
- Images and GIFs through gallery-dl, an optional download that is off by default
- Queue with pause, resume and retry
- Background downloads with notifications on Android (Android limits them to 6 hours a day), toast notifications on Windows
- Share a link to Nagare from another Android app
- `cookies.txt` import for sites that ask you to sign in

**Player**

- Speed, subtitles with adjustable size, resume position
- Mini-player
- Android: double-tap seek, swipe for brightness and volume, picture-in-picture, background playback with lock screen controls
- Windows: keyboard shortcuts
- An external player can be used instead

**Library and interface**

- Search, sort, rename, delete (from the list only or with the file), cleanup of missing files
- Filters, including by source
- Light, dark and OLED themes, optional dynamic colors (Android wallpaper or Windows accent)
- English, Russian and German

## Screenshots

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-home.png" width="250" alt="Home"><br>Home</td>
    <td align="center"><img src="docs/screenshots/02-download-sheet.png" width="250" alt="Download sheet"><br>Before download</td>
    <td align="center"><img src="docs/screenshots/03-downloads.png" width="250" alt="Downloads"><br>Downloads</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-player.png" width="250" alt="Player"><br>Player</td>
    <td align="center"><img src="docs/screenshots/05-settings.png" width="250" alt="Settings"><br>Settings</td>
    <td align="center"><img src="docs/screenshots/06-oled-theme.png" width="250" alt="OLED theme"><br>OLED theme</td>
  </tr>
</table>

<p align="center"><img src="docs/screenshots/07-windows.png" width="780" alt="Nagare on Windows"><br>Windows</p>

## Installation

### Windows

Requires 64-bit Windows 10 (1809) or later.

1. Download `Nagare-Setup.exe` from [Releases](https://github.com/auren0/Nagare/releases).
2. Run it. It installs for the current user and needs no administrator rights.

The installer is not code-signed, so SmartScreen may warn you: choose **More info**, then **Run anyway**.

### Android

Requires Android 7.0 or later.

1. Download an APK from [Releases](https://github.com/auren0/Nagare/releases) on the phone: `Nagare-<version>-android-arm64.apk` for almost every phone from recent years, `...-android-universal.apk` (larger) if that one does not install.
2. Open it. If Android blocks it, tap **Settings** in the dialog and turn on **Allow from this source** for the browser or file manager you used. On Android 7, turn on **Unknown sources** in the security settings.
3. Go back and tap **Install**. You can turn the permission off afterwards.

## How it works

The download work is done by separate tools.

**Windows.** On first run the app downloads about 155 MB from the official GitHub releases of [yt-dlp](https://github.com/yt-dlp/yt-dlp), [ffmpeg (yt-dlp builds)](https://github.com/yt-dlp/FFmpeg-Builds) and [deno](https://github.com/denoland/deno), and checks each file against its published SHA-256 before running it.

**Android.** Python, ffmpeg and the QuickJS JavaScript runtime come inside the APK with youtubedl-android. yt-dlp is updated on first run.

**gallery-dl** is downloaded only when you turn on "Images and GIFs", with a SHA-256 check: the release from Codeberg on Windows, Python packages from PyPI on Android.

yt-dlp and gallery-dl can be updated in Settings.

| What | Windows | Android |
|---|---|---|
| Downloaded files | `Downloads\Nagare` | `Movies/Nagare`, `Music/Nagare`, `Pictures/Nagare` |
| Tools, partial files, cookies | `%LOCALAPPDATA%\app.nagare\Nagare` | app-private storage |
| Library and settings | `%APPDATA%\app.nagare\Nagare` | app-private storage |

Uninstalling on Windows removes the tools and cookies; the library, settings and downloaded files stay.

## Build from source

You need Flutter 3.50.3 (stable). For Android: the Android SDK. For Windows: Visual Studio with the "Desktop development with C++" workload, and [Inno Setup 6](https://jrsoftware.org/isinfo.php) for the installer.

```sh
git clone https://github.com/auren0/Nagare.git nagare
cd nagare
flutter pub get
```

Android (the result is `build/app/outputs/flutter-apk/app-release.apk`):

```sh
flutter build apk --release
```

The released APKs are signed with the project's own key. SHA-256 of the signing certificate, as shown by `apksigner verify --print-certs`:

```
1ce0fe5bdd9424ad9ed986271cb158d223644cf2c09a8e7181c262a8ae2e5a4b
```

To sign your own build, create `android/key.properties` (never commit it) with `storeFile`, `storePassword`, `keyAlias` and `keyPassword`. Without it a release build is signed with the debug key, and such a build cannot be installed over a released one.

Every release has a `SHA256SUMS.txt` with the checksums of its files.

Windows (the installer is `build\installer\Nagare-Setup.exe`):

```sh
flutter build windows --release
ISCC.exe installer.iss
```

## Legal note

You are responsible for what you download. Respect the terms of the sites you use and the rights of authors: download only content that you own, that is freely licensed, or that you have permission to save. Nagare is not affiliated with any of the services named here.

## Credits and licenses

| Project | Used for | License |
|---|---|---|
| [Seal](https://github.com/JunkFood02/Seal) by JunkFood02 | Inspiration for the interface; no code or assets copied | GPL-3.0 |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Downloading | Unlicense |
| [youtubedl-android](https://github.com/yausername/youtubedl-android) | yt-dlp on Android | GPL-3.0 |
| [gallery-dl](https://codeberg.org/mikf/gallery-dl) by Mike Fährmann | Images and GIFs, run as a separate program | GPL-2.0 |
| [FFmpeg](https://ffmpeg.org) | Merging and converting | GPL builds |
| [deno](https://deno.com) | JavaScript for yt-dlp on Windows | MIT |
| [media_kit](https://github.com/media-kit/media-kit) | Player | MIT |
| [Manrope](https://github.com/sharanda/manrope), [Shippori Mincho](https://fonts.google.com/specimen/Shippori+Mincho) | Fonts | OFL 1.1 |
| [Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons) | Icons | MIT |
| [Simple Icons](https://simpleicons.org) | Site logos | CC0 |

## License

[GPL-3.0](LICENSE).
