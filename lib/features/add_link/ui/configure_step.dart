import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/section_label.dart';
import '../../../app/widgets/source_logo.dart';
import '../../../core/models/media.dart';
import '../../../engine/download_engine.dart';
import '../../../engine/resolver/resolver.dart';
import '../../../app/widgets/error_details.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/providers.dart';
import 'resolve_status.dart';
import 'sheet_actions.dart';

/// Choices made before the link is read.
class ConfigureStep extends StatelessWidget {
  const ConfigureStep({
    super.key,
    this.source,
    this.imagesHint = false,
    required this.kind,
    required this.custom,
    required this.height,
    required this.probe,
    required this.onKind,
    required this.onCustom,
    required this.onHeight,
    required this.onStart,
    this.steps = const [],
  });

  /// What the read in progress has tried.
  final List<ResolveStep> steps;

  /// Site of the link, shown with its logo.
  final String? source;

  /// A failed link may hold pictures, which are switched off.
  final bool imagesHint;
  final MediaKind kind;
  final bool custom;
  final int? height;
  final AsyncValue<ProbeResult?> probe;
  final ValueChanged<MediaKind> onKind;
  final ValueChanged<bool> onCustom;
  final ValueChanged<int?> onHeight;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget choice(String label, bool selected, VoidCallback onTap) =>
        FilterChip(
          label: Text(label),
          shape: const StadiumBorder(),
          selected: selected,
          onSelected: (_) => onTap(),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A site without a logo gets a globe and its domain.
        if (source case final source?) ...[
          SourceLogo(source, size: 32),
          const SizedBox(height: 8),
          Text(
            source,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge,
          ),
        ] else
          const Icon(FluentIcons.checkmark_circle_24_regular),
        const SizedBox(height: 16),
        Text(
          l10n.preDownloadTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.preDownloadSubtitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        SectionLabel(l10n.downloadType),
        SegmentedButton<MediaKind>(
          segments: [
            ButtonSegment(value: MediaKind.audio, label: Text(l10n.audio)),
            ButtonSegment(value: MediaKind.video, label: Text(l10n.video)),
          ],
          selected: {kind},
          selectedIcon: const Icon(FluentIcons.checkmark_20_regular),
          onSelectionChanged: (s) => onKind(s.first),
        ),
        SectionLabel(l10n.formatSelection),
        Wrap(
          spacing: 8,
          children: [
            choice(l10n.formatAuto, !custom, () => onCustom(false)),
            choice(l10n.formatCustom, custom, () => onCustom(true)),
          ],
        ),
        if (!custom && kind == MediaKind.video) ...[
          SectionLabel(l10n.preferredQuality),
          Wrap(
            spacing: 8,
            children: [
              choice(l10n.bestQuality, height == null, () => onHeight(null)),
              for (final h in qualityHeights)
                choice('${h}p', height == h, () => onHeight(h)),
            ],
          ),
        ],
        if (probe.isLoading) ...[
          const SizedBox(height: 16),
          ResolveStatus(steps),
        ] else if (probe.hasError) ...[
          const SizedBox(height: 16),
          ErrorDetails(
            switch (probe.error) {
              EngineException(:final message) => message,
              final other => '$other',
            },
            kind: switch (probe.error) {
              ResolveException(:final kind) => kind,
              _ => null,
            },
          ),
          if (imagesHint)
            Text(
              l10n.imagesHint,
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ],
        SheetActions(
          confirmLabel: probe.hasError ? l10n.retry : l10n.startDownload,
          confirmIcon: probe.hasError
              ? FluentIcons.arrow_clockwise_20_regular
              : FluentIcons.arrow_download_20_regular,
          onConfirm: probe.isLoading ? null : onStart,
        ),
      ],
    );
  }
}
