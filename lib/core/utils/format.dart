import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

String formatDuration(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final seconds = two(d.inSeconds % 60);
  if (d.inHours == 0) return '${d.inMinutes}:$seconds';
  return '${d.inHours}:${two(d.inMinutes % 60)}:$seconds';
}

String formatSize(AppLocalizations l10n, int bytes) {
  const mb = 1024 * 1024;
  const gb = 1024 * mb;
  final format = NumberFormat('0.#', l10n.localeName);
  return bytes >= gb
      ? l10n.sizeGb(format.format(bytes / gb))
      : l10n.sizeMb(format.format(bytes / mb));
}
