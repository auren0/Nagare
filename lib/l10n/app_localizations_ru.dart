// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String playlistSelected(int selected, int total) {
    return 'Выбрано $selected из $total';
  }

  @override
  String get selectNone => 'Снять всё';

  @override
  String downloadCount(int count) {
    return 'Скачать ($count)';
  }

  @override
  String playlistDone(int done, int total) {
    return 'Готово $done из $total';
  }

  @override
  String playlistFailed(int count) {
    return 'Ошибок: $count';
  }

  @override
  String get pauseAll => 'Приостановить все';

  @override
  String get resumeAll => 'Продолжить все';

  @override
  String get showItems => 'Показать список';

  @override
  String get hideItems => 'Свернуть';

  @override
  String get search => 'Поиск';

  @override
  String get clearSearch => 'Очистить';

  @override
  String get sort => 'Сортировка';

  @override
  String get sortNewest => 'Сначала новые';

  @override
  String get sortOldest => 'Сначала старые';

  @override
  String get sortName => 'По названию';

  @override
  String get sortSize => 'Сначала большие';

  @override
  String get rename => 'Переименовать';

  @override
  String get titleLabel => 'Название';

  @override
  String missingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не найдено $count файлов',
      few: 'Не найдено $count файла',
      one: 'Не найден $count файл',
    );
    return '$_temp0';
  }

  @override
  String get cleanUp => 'Убрать';

  @override
  String removedMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Убрано $count записей без файлов',
      few: 'Убрано $count записи без файлов',
      one: 'Убрана $count запись без файла',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Отменить';

  @override
  String get deleteOneTitle => 'Удалить?';

  @override
  String get remove => 'Убрать';

  @override
  String get themeOled => 'OLED (чёрная)';

  @override
  String get fontsCredit => 'Шрифты';

  @override
  String get delete => 'Удалить';

  @override
  String get removeFromList => 'Только убрать из списка';

  @override
  String get removeFromListDesc => 'Файл останется на устройстве';

  @override
  String get deleteFile => 'Удалить вместе с файлом';

  @override
  String get deleteFileDesc => 'Файл будет удалён с устройства';

  @override
  String get deleteFileRecycle => 'Файл переместится в корзину';

  @override
  String get deleteUnfinished => 'Удалить загрузку';

  @override
  String get deleteUnfinishedDesc => 'Остановит её и удалит недокачанные файлы';

  @override
  String get select => 'Выбрать';

  @override
  String get selectAll => 'Выбрать всё';

  @override
  String get volume => 'Громкость';

  @override
  String get homeHint => 'Вставьте ссылку, чтобы скачать видео, аудио или файл';

  @override
  String deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count элементов?',
      few: 'Удалить $count элемента?',
      one: 'Удалить $count элемент?',
    );
    return '$_temp0';
  }

  @override
  String selected(int count) {
    return 'Выбрано: $count';
  }

  @override
  String deleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось удалить $count файлов',
      few: 'Не удалось удалить $count файла',
      one: 'Не удалось удалить $count файл',
    );
    return '$_temp0';
  }

  @override
  String get etaUnderMinute => 'осталось меньше минуты';

  @override
  String etaMinutes(int count) {
    return 'осталось около $count мин';
  }

  @override
  String etaHours(int hours, int minutes) {
    return 'осталось около $hours ч $minutes мин';
  }

  @override
  String get clipboardEmpty => 'Буфер обмена пуст';

  @override
  String get noLinkInClipboard => 'В буфере обмена нет ссылки';

  @override
  String get closeMessage => 'Закрыть';

  @override
  String get hideCard => 'Убрать с главной';

  @override
  String get images => 'Картинки';

  @override
  String get imagesAndGifs => 'Картинки и GIF';

  @override
  String get imagesSwitch => 'Скачивать картинки';

  @override
  String imagesDescription(String size) {
    return 'Pinterest и другие ссылки на картинки. Скачает gallery-dl ($size).';
  }

  @override
  String get updateGalleryDl => 'Обновить gallery-dl';

  @override
  String get imagesHint =>
      'Чтобы скачать картинку, включите «Картинки и GIF»: Настройки > Общие.';

  @override
  String get galleryCredit =>
      'Скачивает картинки. Автор Mike Fährmann, запускается отдельной программой.';

  @override
  String get viewImage => 'Посмотреть';

  @override
  String get previous => 'Назад';

  @override
  String get next => 'Далее';

  @override
  String get play => 'Воспроизвести';

  @override
  String get appSection => 'Приложение';

  @override
  String get engine => 'Движок загрузки';

  @override
  String get paste => 'Вставить';

  @override
  String get preparing => 'Подготовка…';

  @override
  String get download => 'Скачать';

  @override
  String get video => 'Видео';

  @override
  String get audio => 'Аудио';

  @override
  String get subtitles => 'Субтитры';

  @override
  String get invalidLink =>
      'Введите ссылку, начинающуюся с http:// или https://';

  @override
  String get probeFailed => 'Не удалось прочитать ссылку';

  @override
  String playlistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count элементов',
      few: '$count элемента',
      one: '$count элемент',
    );
    return '$_temp0';
  }

  @override
  String get libraryEmpty => 'Пока пусто';

  @override
  String get statusQueued => 'В очереди';

  @override
  String get statusRunning => 'Загрузка';

  @override
  String get statusProcessing => 'Обработка';

  @override
  String get statusPaused => 'Пауза';

  @override
  String get statusDone => 'Готово';

  @override
  String get statusFailed => 'Ошибка';

  @override
  String get pause => 'Пауза';

  @override
  String get resume => 'Продолжить';

  @override
  String get retry => 'Повторить';

  @override
  String get openVideoIn => 'Открывать видео';

  @override
  String get openAudioIn => 'Открывать аудио';

  @override
  String get builtInPlayer => 'Во встроенном плеере';

  @override
  String get externalPlayer => 'Во внешнем плеере';

  @override
  String get skipBack => 'Назад на 10 секунд';

  @override
  String get skipForward => 'Вперёд на 10 секунд';

  @override
  String get speed => 'Скорость';

  @override
  String get subtitlesOff => 'Выключены';

  @override
  String subtitleTrack(int number) {
    return 'Дорожка $number';
  }

  @override
  String get fullscreen => 'Во весь экран';

  @override
  String get exitFullscreen => 'Выйти из полного экрана';

  @override
  String get mute => 'Выключить звук';

  @override
  String get unmute => 'Включить звук';

  @override
  String get cannotPlay => 'Этот файл не воспроизводится';

  @override
  String get fileMissing => 'Файла больше нет';

  @override
  String get notFound => 'Файл не найден';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Системный';

  @override
  String get engineUpToDate => 'Установлена последняя версия yt-dlp';

  @override
  String get engineVersion => 'Версия движка';

  @override
  String get updateEngine => 'Обновить yt-dlp';

  @override
  String get cookies => 'Cookies';

  @override
  String get cookiesImported => 'cookies.txt импортирован';

  @override
  String get cookiesMissing => 'Нет cookies';

  @override
  String get cookiesImport => 'Импортировать cookies.txt';

  @override
  String get cookiesWarning =>
      'Экспериментально. Файл даёт доступ к вашим аккаунтам: никому его не передавайте.';

  @override
  String get openFile => 'Открыть';

  @override
  String sizeMb(String value) {
    return '$value МБ';
  }

  @override
  String sizeGb(String value) {
    return '$value ГБ';
  }

  @override
  String sizeKb(String value) {
    return '$value КБ';
  }

  @override
  String get files => 'Файлы';

  @override
  String foundOnPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На странице найдено $count элементов',
      few: 'На странице найдено $count элемента',
      one: 'На странице найден $count элемент',
    );
    return '$_temp0';
  }

  @override
  String get stream => 'Поток';

  @override
  String get fileName => 'Имя файла';

  @override
  String get fileType => 'Тип';

  @override
  String get fileSize => 'Размер';

  @override
  String get unknownValue => 'Неизвестно';

  @override
  String get showInFolder => 'Показать в папке';

  @override
  String get riskyTitle => 'Этот файл может запускать программы';

  @override
  String get riskyOpen =>
      'Nagare не запускает программы и скрипты. Запускайте сами, только если доверяете источнику.';

  @override
  String get riskySave =>
      'Это программа, установщик или скрипт. Он может навредить устройству. Скачивайте, только если доверяете источнику.';

  @override
  String get riskyMenu => 'Программа: показать в папке';

  @override
  String get videoLink => 'Ссылка';

  @override
  String get downloads => 'Загрузки';

  @override
  String get settings => 'Настройки';

  @override
  String get preDownloadTitle => 'Параметры перед загрузкой';

  @override
  String get preDownloadSubtitle => 'Настройте эту загрузку';

  @override
  String get downloadType => 'Тип загрузки';

  @override
  String get formatSelection => 'Выбор формата';

  @override
  String get formatAuto => 'Автоматический';

  @override
  String get formatCustom => 'Пользовательский';

  @override
  String get preferredQuality => 'Предпочитаемое качество';

  @override
  String get bestQuality => 'Наилучшее';

  @override
  String get cancel => 'Отменить';

  @override
  String get startDownload => 'Начать загрузку';

  @override
  String get general => 'Основные';

  @override
  String get generalDesc => 'Плеер, версия и обновление yt-dlp';

  @override
  String get format => 'Формат';

  @override
  String get formatDesc => 'Качество видео по умолчанию';

  @override
  String get network => 'Сеть';

  @override
  String get networkDesc => 'Файлы cookie';

  @override
  String get appearance => 'Оформление';

  @override
  String get appearanceDesc => 'Тёмная тема, динамические цвета, язык';

  @override
  String get about => 'О приложении';

  @override
  String get aboutDesc => 'Лицензия и благодарности';

  @override
  String get dynamicColor => 'Динамические цвета';

  @override
  String get dynamicColorDesc => 'Цвета обоев или акцентный цвет Windows';

  @override
  String get more => 'Ещё';

  @override
  String get license => 'Лицензия: GPL-3.0';

  @override
  String get sealCredit => 'Интерфейс повторяет Seal от JunkFood02 (GPL-3.0).';

  @override
  String get licenses => 'Лицензии открытого ПО';

  @override
  String get filterEmpty => 'Под фильтры ничего не подходит';

  @override
  String notificationActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скачивается $count файлов',
      few: 'Скачиваются $count файла',
      one: 'Скачивается $count файл',
    );
    return '$_temp0';
  }

  @override
  String get notificationDone => 'Загрузка завершена';

  @override
  String get channelProgress => 'Текущие загрузки';

  @override
  String get channelResults => 'Завершённые загрузки';

  @override
  String get channelPlayback => 'Воспроизведение';

  @override
  String autoSubtitle(String name) {
    return '$name (авто)';
  }

  @override
  String get errorDetails => 'Подробности';

  @override
  String get errorTimeLimit =>
      'Пауза: Android ограничивает фоновые загрузки 6 часами в сутки. Нажмите «Продолжить».';

  @override
  String get errorNoSpace => 'Недостаточно места на устройстве';

  @override
  String get errorUnsupported => 'Этот сайт или ссылка не поддерживается';

  @override
  String get errorBadCookies => 'Это не файл cookies.txt в формате Netscape';

  @override
  String get errorNoApp => 'Нет приложения, которое открывает этот файл';

  @override
  String get errorDrm =>
      'Файл защищён от копирования (DRM), скачать его нельзя';

  @override
  String get errorAge =>
      'Есть возрастное ограничение. Импортируйте cookies из браузера с вашим входом: Настройки > Сеть.';

  @override
  String get errorGeo => 'Недоступно в вашей стране';

  @override
  String get errorLogin =>
      'Сайт требует входа. Импортируйте cookies: Настройки > Сеть.';

  @override
  String get errorTooMany => 'Слишком много запросов. Попробуйте позже.';

  @override
  String get errorForbidden =>
      'Сайт отклонил запрос. Попробуйте ещё раз или обновите yt-dlp: Настройки > Основные.';

  @override
  String get errorNotStarted =>
      'Трансляция ещё не началась или уже закончилась';

  @override
  String get errorUnavailable =>
      'Не найдено: возможно, удалено или ссылка неверна';

  @override
  String get errorProbeTimeout =>
      'Сайт не ответил за 45 секунд. Проверьте соединение и повторите.';

  @override
  String get errorNetwork =>
      'Нет связи с сайтом. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get errorNoPictures => 'По этой ссылке нет картинок';

  @override
  String get errorNoMedia => 'По этой ссылке не найдено видео или аудио';

  @override
  String get errorNothingFound =>
      'По этой ссылке нечего скачать. Возможно, сайт не поддерживается.';

  @override
  String get stepMedia => 'Ищем видео и аудио (yt-dlp)';

  @override
  String get stepPictures => 'Ищем картинки (gallery-dl)';

  @override
  String get stepFile => 'Проверяем, не файл ли это';

  @override
  String get stepPage => 'Просматриваем страницу';

  @override
  String get errorUnknown => 'Что-то пошло не так';

  @override
  String get pictureInPicture => 'Картинка в картинке';

  @override
  String get stopPlayback => 'Остановить воспроизведение';

  @override
  String get showScrollbar => 'Показывать полосу прокрутки';

  @override
  String get subtitleSize => 'Размер субтитров';

  @override
  String get sizeSmall => 'Мелкие';

  @override
  String get sizeMedium => 'Средние';

  @override
  String get sizeLarge => 'Крупные';

  @override
  String setupDownloading(String component, String percent) {
    return 'Загрузка $component… $percent';
  }
}
