<p align="center">
  <img src="docs/assets/icon-rounded.png" width="128" alt="Nagare icon">
</p>

<h1 align="center">Nagare (流れ)</h1>

<p align="center">A downloader for video, audio, pictures and files, with a built-in player, for Android and Windows.</p>

<p align="center"><b>English</b> | <a href="README.ru.md">Русский</a></p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20Windows-lightgrey" alt="Platform: Android | Windows">
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter" alt="Flutter 3.50">
  <a href="https://github.com/auren0/Nagare/releases/latest"><img src="https://img.shields.io/github/v/release/auren0/Nagare" alt="Latest release"></a>
  <a href="https://github.com/auren0/Nagare/stargazers"><img src="https://img.shields.io/github/stars/auren0/Nagare" alt="Stars"></a>
</p>

---

Nagare downloads video, audio, pictures and other files from links and plays the media in the same app. It is a Flutter interface over [yt-dlp](https://github.com/yt-dlp/yt-dlp), modelled on [Seal](https://github.com/JunkFood02/Seal).

## Features

**Downloading**

- YouTube, TikTok, Instagram, Pinterest and the other [sites yt-dlp supports](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md)
- Video or audio, quality choice, subtitles embedded into the file
- Any file by its direct link, and media found in the source of a page ([how](#what-a-link-can-give))
- Playlists: pick the entries, follow overall progress, pause or resume all
- Images and GIFs through gallery-dl, an optional download that is off by default
- Queue with pause, resume and retry
- Background downloads with notifications on Android (Android limits them to 6 hours a day), toast notifications on Windows
- Share a link to Nagare from another Android app
- `cookies.txt` import for sites that ask you to sign in (**experimental**: tested only with a dummy file, not with a real signed-in account). The file is sensitive: it gives access to your accounts, so never share it

**Player**

- Speed, subtitles with adjustable size, resume position
- Mini-player
- Android: double-tap seek, swipe for brightness and volume, picture-in-picture, background playback with lock screen controls
- Windows: keyboard shortcuts
- An external player can be used instead

**Library and interface**

- Search, sort, rename, delete (from the list only or with the file), cleanup of missing files
- Filters, including by type and source
- Light, dark and OLED themes, optional dynamic colors (Android wallpaper or Windows accent)
- English, Russian and German

## What a link can give

A pasted link is tried in this order. The screen shows which step is running; each one can be cancelled and gives up after 45 seconds.

1. **yt-dlp**, including its generic extractor: the sites it supports and many videos embedded in other pages, HLS and DASH streams among them.
2. **gallery-dl**, for pictures and GIFs, when "Images and GIFs" is on.
3. **A direct file**, of any type: video, audio, pictures, PDF, archives, programs. The name, type and size are shown first and the name can be changed. The download can be paused and resumed; if the server does not support that, it starts over.
4. **A page scan**: the page's source is read for video and audio links (`og:video`, `<video>`, `<source>`, JSON-LD, `.mp4`, `.m3u8`, `.mpd` and the like), and you choose from what was found.

If nothing works, the app says why (protected, sign-in needed, not supported, network) and keeps the full log under **Details**.

### Limits

- **No DRM or paywall circumvention.** Protected streams are refused. What a site shows to everyone, such as a trailer, may be found and downloaded; the protected programme behind it cannot.
- Pages that need you to sign in work only as far as your imported `cookies.txt` reaches (experimental, see above; never share that file).
- The page scan does not run scripts, so a player that builds its address in the browser is not found.
- Only `http` and `https` links, and no more than 10 redirects.
- Programs, installers and scripts (`exe`, `msi`, `apk`, `bat`, `ps1`, `sh`, `jar`, `scr` and similar) come with a warning. Nagare never opens or runs them; it can only show them in their folder. On Windows they are marked as downloaded from the internet. A warning is not a virus check.
- File names from servers are cleaned up, and a download that would not fit on the drive is stopped with a message.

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

1. Download an APK from [Releases](https://github.com/auren0/Nagare/releases) on the phone: `Nagare-<version>-android-arm64-v8a.apk` for almost every phone from recent years, `...-armeabi-v7a.apk` for old 32-bit phones, `...-x86_64.apk` for emulators, `...-universal.apk` (larger) if you are not sure.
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
| Downloaded files | `Downloads\Nagare` | `Movies/Nagare`, `Music/Nagare`, `Pictures/Nagare`, `Download/Nagare` |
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

You are responsible for what you download. Respect the terms of the sites you use and the rights of authors: download only content that you own, that is freely licensed, or that you have permission to save. That a link can be downloaded does not mean you may. Nagare does not circumvent DRM, paywalls or other access controls. Files from the internet can be harmful: open a program only if you trust where it came from. Nagare is not affiliated with any of the services named here.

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
| [html](https://pub.dev/packages/html) | Reading pages for media links | MIT |
| [Manrope](https://github.com/sharanda/manrope), [Shippori Mincho](https://fonts.google.com/specimen/Shippori+Mincho) | Fonts | OFL 1.1 |
| [Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons) | Icons | MIT |
| [Simple Icons](https://simpleicons.org) | Site logos | CC0 |

## License

[GPL-3.0](LICENSE).
