# Nagare

Video downloader and player for Android and Windows, built with Flutter on top of yt-dlp.

## Windows installer

```
flutter build windows --release
ISCC.exe installer.iss   # Inno Setup 6; result: build\installer\Nagare-Setup.exe
```

On first run the app downloads yt-dlp, ffmpeg and deno from their official releases and checks SHA-256.

## Credits

The interface follows [Seal](https://github.com/JunkFood02/Seal) by JunkFood02 (GPL-3.0).
Seal's code and assets are not copied. Font: Manrope (OFL). Icons: Fluent UI System Icons (MIT).

## License

GPL-3.0, see [LICENSE](LICENSE).
