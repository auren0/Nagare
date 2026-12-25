import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

String formatDuration(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final seconds = two(d.inSeconds % 60);
  if (d.inHours == 0) return '${d.inMinutes}:$seconds';
  return '${d.inHours}:${two(d.inMinutes % 60)}:$seconds';
}

/// Non-empty parts of a details line.
String joinFacts(Iterable<String?> parts) =>
    parts.nonNulls.where((part) => part.isNotEmpty).join(' · ');

/// "1080p MP4"; either part may be unknown.
String formatQuality(int? resolution, String? format) => [
  if (resolution != null) '${resolution}p',
  if (format != null) format.toUpperCase(),
].join(' ');

/// "about 2 min left", from the steps of `EtaEstimator`.
String formatEta(AppLocalizations l10n, Duration left) {
  if (left.inMinutes < 1) return l10n.etaUnderMinute;
  if (left.inHours < 1) return l10n.etaMinutes(left.inMinutes);
  return l10n.etaHours(left.inHours, left.inMinutes % 60);
}

String formatSize(AppLocalizations l10n, int bytes) {
  const mb = 1024 * 1024;
  const gb = 1024 * mb;
  final format = NumberFormat('0.#', l10n.localeName);
  // Documents are often far smaller than a megabyte.
  if (bytes < mb) return l10n.sizeKb(format.format(bytes / 1024));
  return bytes >= gb
      ? l10n.sizeGb(format.format(bytes / gb))
      : l10n.sizeMb(format.format(bytes / mb));
}
