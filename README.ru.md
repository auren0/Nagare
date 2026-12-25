<p align="center">
  <img src="docs/assets/icon-rounded.png" width="128" alt="Значок Nagare">
</p>

<h1 align="center">Nagare (流れ)</h1>

<p align="center">Загрузчик видео, аудио, картинок и файлов со встроенным плеером для Android и Windows.</p>

<p align="center"><a href="README.md">English</a> | <b>Русский</b></p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue" alt="License: GPL-3.0"></a>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20Windows-lightgrey" alt="Platform: Android | Windows">
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter" alt="Flutter 3.50">
  <a href="https://github.com/auren0/Nagare/releases/latest"><img src="https://img.shields.io/github/v/release/auren0/Nagare" alt="Latest release"></a>
  <a href="https://github.com/auren0/Nagare/stargazers"><img src="https://img.shields.io/github/stars/auren0/Nagare" alt="Stars"></a>
</p>

---

Nagare скачивает по ссылке видео, аудио, картинки и другие файлы, а видео и аудио проигрывает в том же приложении. Это интерфейс на Flutter поверх [yt-dlp](https://github.com/yt-dlp/yt-dlp), сделанный по образцу [Seal](https://github.com/JunkFood02/Seal).

## Возможности

**Загрузка**

- YouTube, TikTok, Instagram, Pinterest и остальные [сайты, которые поддерживает yt-dlp](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md)
- Видео или аудио, выбор качества, субтитры внутри файла
- Любой файл по прямой ссылке и медиа, найденное в коде страницы ([как это работает](#что-можно-скачать-по-ссылке))
- Плейлисты: выбор элементов, общий прогресс, пауза и продолжение всех сразу
- Картинки и GIF через gallery-dl: он скачивается отдельно и по умолчанию выключен
- Очередь с паузой, продолжением и повтором
- Фоновые загрузки с уведомлениями на Android (система ограничивает их 6 часами в сутки), всплывающие уведомления на Windows
- Отправка ссылки в Nagare из другого приложения Android
- Импорт `cookies.txt` для сайтов, которые требуют входа (**экспериментально**: проверен только на файле-пустышке, не на настоящем аккаунте). Это секретный файл: он даёт доступ к вашим аккаунтам, никому его не передавайте

**Плеер**

- Скорость, субтитры с настраиваемым размером, продолжение с места остановки
- Мини-плеер
- Android: перемотка двойным касанием, яркость и громкость свайпом, «картинка в картинке», фоновое воспроизведение с управлением на экране блокировки
- Windows: горячие клавиши
- Вместо встроенного можно выбрать внешний плеер

**Библиотека и интерфейс**

- Поиск, сортировка, переименование, удаление (только из списка или вместе с файлом), очистка записей об отсутствующих файлах
- Фильтры, в том числе по типу и источнику
- Светлая, тёмная и OLED-тема, по желанию динамические цвета (обои Android или акцентный цвет Windows)
- Английский, русский и немецкий языки

## Что можно скачать по ссылке

Вставленная ссылка проверяется в таком порядке. На экране видно, какой шаг идёт; каждый можно отменить, и каждый сдаётся через 45 секунд.

1. **yt-dlp**, включая его универсальный экстрактор: поддерживаемые сайты и многие видео, встроенные в другие страницы, в том числе потоки HLS и DASH.
2. **gallery-dl** для картинок и GIF, если включены «Картинки и GIF».
3. **Прямой файл** любого типа: видео, аудио, картинки, PDF, архивы, программы. Сначала показываются имя, тип и размер, имя можно изменить. Загрузку можно приостановить и продолжить; если сервер этого не умеет, она начнётся заново.
4. **Поиск на странице**: в коде страницы ищутся ссылки на видео и аудио (`og:video`, `<video>`, `<source>`, JSON-LD, `.mp4`, `.m3u8`, `.mpd` и подобные), и вы выбираете из найденного.

Если ничего не сработало, приложение объясняет причину (защита, нужен вход, сайт не поддерживается, сеть), а полный журнал лежит под кнопкой **«Подробности»**.

### Ограничения

- **DRM и платный доступ не обходятся.** Защищённые потоки отклоняются. То, что сайт показывает всем, например трейлер, может найтись и скачаться; защищённая программа за ним — нет.
- Страницы, требующие входа, работают только настолько, насколько позволяет импортированный `cookies.txt` (экспериментально, см. выше; никому не передавайте этот файл).
- Поиск на странице не выполняет скрипты, поэтому плеер, собирающий адрес в браузере, не найдётся.
- Только ссылки `http` и `https` и не больше 10 перенаправлений.
- О программах, установщиках и скриптах (`exe`, `msi`, `apk`, `bat`, `ps1`, `sh`, `jar`, `scr` и подобных) приложение предупреждает. Nagare никогда их не открывает и не запускает, а может только показать в папке. В Windows они помечаются как скачанные из интернета. Предупреждение — не проверка на вирусы.
- Имена файлов с серверов очищаются, а загрузка, которая не поместится на диск, останавливается с сообщением.

## Скриншоты

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-home.png" width="250" alt="Главный экран"><br>Главный экран</td>
    <td align="center"><img src="docs/screenshots/02-download-sheet.png" width="250" alt="Окно загрузки"><br>Перед загрузкой</td>
    <td align="center"><img src="docs/screenshots/03-downloads.png" width="250" alt="Загрузки"><br>Загрузки</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-player.png" width="250" alt="Плеер"><br>Плеер</td>
    <td align="center"><img src="docs/screenshots/05-settings.png" width="250" alt="Настройки"><br>Настройки</td>
    <td align="center"><img src="docs/screenshots/06-oled-theme.png" width="250" alt="OLED-тема"><br>OLED-тема</td>
  </tr>
</table>

<p align="center"><img src="docs/screenshots/07-windows.png" width="780" alt="Nagare в Windows"><br>Windows</p>

## Установка

### Windows

Нужна 64-битная Windows 10 (1809) или новее.

1. Скачайте `Nagare-Setup.exe` из [Releases](https://github.com/auren0/Nagare/releases).
2. Запустите его. Приложение ставится для текущего пользователя, права администратора не нужны.

Установщик не подписан, поэтому SmartScreen может показать предупреждение: нажмите **Подробнее**, затем **Выполнить в любом случае**.

### Android

Нужен Android 7.0 или новее.

1. Скачайте APK из [Releases](https://github.com/auren0/Nagare/releases) на телефон: `Nagare-<версия>-android-arm64-v8a.apk` подходит почти всем телефонам последних лет, `...-armeabi-v7a.apk` — старым 32-битным, `...-x86_64.apk` — эмуляторам; если не уверены, берите `...-universal.apk` (он больше по размеру).
2. Откройте его. Если Android блокирует установку, нажмите **Настройки** в окне и включите **Разрешить установку из этого источника** для браузера или файлового менеджера, которым открыли файл. На Android 7 включите **Неизвестные источники** в настройках безопасности.
3. Вернитесь и нажмите **Установить**. Разрешение потом можно выключить.

## Как это работает

Загрузкой занимаются отдельные инструменты.

**Windows.** При первом запуске приложение скачивает около 155 МБ из официальных релизов GitHub: [yt-dlp](https://github.com/yt-dlp/yt-dlp), [ffmpeg (сборки yt-dlp)](https://github.com/yt-dlp/FFmpeg-Builds) и [deno](https://github.com/denoland/deno). Перед запуском каждый файл сверяется с опубликованной суммой SHA-256.

**Android.** Python, ffmpeg и JavaScript-движок QuickJS идут внутри APK вместе с youtubedl-android. yt-dlp обновляется при первом запуске.

**gallery-dl** скачивается, только если включить «Картинки и GIF», с проверкой SHA-256: на Windows это релиз с Codeberg, на Android пакеты Python из PyPI.

yt-dlp и gallery-dl можно обновить в настройках.

| Что | Windows | Android |
|---|---|---|
| Скачанные файлы | `Downloads\Nagare` | `Movies/Nagare`, `Music/Nagare`, `Pictures/Nagare`, `Download/Nagare` |
| Инструменты, незаконченные загрузки, cookies | `%LOCALAPPDATA%\app.nagare\Nagare` | закрытая память приложения |
| Библиотека и настройки | `%APPDATA%\app.nagare\Nagare` | закрытая память приложения |

При удалении в Windows стираются инструменты и cookies; библиотека, настройки и скачанные файлы остаются.

## Сборка из исходников

Нужен Flutter 3.50.3 (stable). Для Android: Android SDK. Для Windows: Visual Studio с компонентом «Разработка классических приложений на C++», а для установщика [Inno Setup 6](https://jrsoftware.org/isinfo.php).

```sh
git clone https://github.com/auren0/Nagare.git nagare
cd nagare
flutter pub get
```

Android (результат: `build/app/outputs/flutter-apk/app-release.apk`):

```sh
flutter build apk --release
```

APK из релизов подписаны ключом проекта. SHA-256 сертификата подписи, как его показывает `apksigner verify --print-certs`:

```
1ce0fe5bdd9424ad9ed986271cb158d223644cf2c09a8e7181c262a8ae2e5a4b
```

Чтобы подписывать свою сборку, создайте `android/key.properties` (не коммитьте его) со строками `storeFile`, `storePassword`, `keyAlias` и `keyPassword`. Без него release-сборка подписывается отладочным ключом, и её нельзя поставить поверх версии из релиза.

В каждом релизе есть `SHA256SUMS.txt` с контрольными суммами файлов.

Windows (установщик: `build\installer\Nagare-Setup.exe`):

```sh
flutter build windows --release
ISCC.exe installer.iss
```

## Правовая оговорка

За то, что вы скачиваете, отвечаете вы. Соблюдайте правила сайтов и права авторов: скачивайте только своё, свободно лицензированное или то, что вам разрешили сохранить. То, что ссылку можно скачать, ещё не значит, что это разрешено. Nagare не обходит DRM, платный доступ и другие ограничения. Файлы из интернета могут быть опасны: открывайте программы, только если доверяете источнику. Nagare не связан ни с одним из названных здесь сервисов.

## Благодарности и лицензии

| Проект | Для чего | Лицензия |
|---|---|---|
| [Seal](https://github.com/JunkFood02/Seal), автор JunkFood02 | Образец интерфейса; код и ресурсы не копировались | GPL-3.0 |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | Загрузка | Unlicense |
| [youtubedl-android](https://github.com/yausername/youtubedl-android) | yt-dlp на Android | GPL-3.0 |
| [gallery-dl](https://codeberg.org/mikf/gallery-dl), автор Mike Fährmann | Картинки и GIF, запускается отдельной программой | GPL-2.0 |
| [FFmpeg](https://ffmpeg.org) | Склейка и конвертация | GPL-сборки |
| [deno](https://deno.com) | JavaScript для yt-dlp на Windows | MIT |
| [media_kit](https://github.com/media-kit/media-kit) | Плеер | MIT |
| [html](https://pub.dev/packages/html) | Разбор страниц при поиске медиа | MIT |
| [Manrope](https://github.com/sharanda/manrope), [Shippori Mincho](https://fonts.google.com/specimen/Shippori+Mincho) | Шрифты | OFL 1.1 |
| [Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons) | Значки | MIT |
| [Simple Icons](https://simpleicons.org) | Логотипы сайтов | CC0 |

## Лицензия

[GPL-3.0](LICENSE).
