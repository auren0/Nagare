import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/file_icon.dart';
import '../../../app/widgets/source_logo.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../core/models/media.dart';
import '../../../core/utils/file_name.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/source_name.dart';
import '../../../l10n/app_localizations.dart';
import '../enqueue.dart';
import 'risk_note.dart';
import 'sheet_actions.dart';

/// A file behind a link: what it is, and the name to save it as.
class FileStep extends ConsumerStatefulWidget {
  const FileStep({super.key, required this.file});

  final FileInfo file;

  @override
  ConsumerState<FileStep> createState() => _FileStepState();
}

class _FileStepState extends ConsumerState<FileStep> {
  late final _name = TextEditingController(text: widget.file.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String get _safe => safeFileName(_name.text, fallback: widget.file.name);

  void _download() {
    final file = widget.file;
    enqueue(
      ref,
      FileInfo(
        url: file.url,
        title: _safe,
        size: file.size,
        contentType: file.contentType,
        referer: file.referer,
      ),
      kind: MediaKind.file,
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final file = widget.file;
    final name = _safe;
    final suffix = extensionSuffix(name);
    final extension = suffix.isEmpty ? null : suffix.substring(1).toLowerCase();
    final picture = kindForName(name) == MediaKind.image;
    final risky =
        isRiskyName(name) ||
        isRiskyExtension(extensionForType(file.contentType));
    final source = sourceName(file.referer ?? file.url);
    Widget fact(IconData icon, String label, String value) => ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
    final facts = [
      fact(
        fileIcon(extension),
        l10n.fileType,
        [
          ?extension?.toUpperCase(),
          ?file.contentType,
        ].join(' · ').ifEmpty(l10n.unknownValue),
      ),
      fact(
        FluentIcons.database_24_regular,
        l10n.fileSize,
        file.size == null ? l10n.unknownValue : formatSize(l10n, file.size!),
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (picture)
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: SizedBox(
              height: 180,
              child: Image.network(
                file.url,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Icon(fileIcon(extension), size: 48),
              ),
            ),
          )
        else
          Icon(fileIcon(extension), size: 48, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        if (source != null)
          // The line takes the whole width unless told its own.
          Center(
            child: IntrinsicWidth(
              child: SourceText(source, source, maxLines: 1),
            ),
          ),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.fileName,
            prefixIcon: const Icon(FluentIcons.rename_20_regular),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        for (final (i, tile) in facts.indexed)
          GroupItem(first: i == 0, last: i == facts.length - 1, child: tile),
        if (risky) const RiskNote(),
        SheetActions(confirmLabel: l10n.download, onConfirm: _download),
      ],
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}
