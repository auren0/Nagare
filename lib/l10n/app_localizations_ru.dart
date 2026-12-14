// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get navLibrary => 'Медиатека';

  @override
  String get navQueue => 'Очередь';

  @override
  String get navSettings => 'Настройки';

  @override
  String get addLinkHint => 'Вставьте ссылку';

  @override
  String get paste => 'Вставить';

  @override
  String get find => 'Найти';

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
  String get addedToQueue => 'Добавлено в очередь';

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
  String get queueEmpty => 'Загрузок нет';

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
  String get remove => 'Убрать';

  @override
  String get playerStub => 'Плеер пока не готов';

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
  String get engineVersion => 'Версия движка';

  @override
  String get debug => 'Отладка';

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
  String get openFile => 'Открыть';

  @override
  String sizeMb(String value) {
    return '$value МБ';
  }

  @override
  String sizeGb(String value) {
    return '$value ГБ';
  }
}
