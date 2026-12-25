import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/file_name.dart';

/// The icon of a file type, by its extension without the dot.
IconData fileIcon(String? extension) => switch (extension?.toLowerCase()) {
  'pdf' => FluentIcons.document_pdf_24_regular,
  'zip' ||
  'rar' ||
  '7z' ||
  'gz' ||
  'tgz' ||
  'tar' ||
  'xz' ||
  'bz2' => FluentIcons.folder_zip_24_regular,
  'txt' ||
  'md' ||
  'log' ||
  'doc' ||
  'docx' ||
  'odt' ||
  'rtf' => FluentIcons.document_text_24_regular,
  'xls' || 'xlsx' || 'ods' || 'csv' => FluentIcons.document_table_24_regular,
  'mp4' ||
  'mkv' ||
  'webm' ||
  'mov' ||
  'avi' => FluentIcons.movies_and_tv_24_regular,
  'mp3' ||
  'm4a' ||
  'ogg' ||
  'opus' ||
  'wav' ||
  'flac' => FluentIcons.music_note_2_24_regular,
  'jpg' ||
  'jpeg' ||
  'png' ||
  'gif' ||
  'webp' ||
  'bmp' ||
  'svg' => FluentIcons.image_24_regular,
  'epub' || 'mobi' => FluentIcons.book_24_regular,
  final e when isRiskyExtension(e) => FluentIcons.app_generic_24_regular,
  _ => FluentIcons.document_24_regular,
};
