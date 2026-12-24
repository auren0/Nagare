import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../app/widgets/toast.dart';
import '../../../core/models/media.dart';
import '../../../engine/engine_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'choice_tile.dart';
import 'engine_error.dart';
import 'images_group.dart';
import 'setting_tile.dart';

class GeneralPage extends ConsumerStatefulWidget {
  const GeneralPage({super.key});

  @override
  ConsumerState<GeneralPage> createState() => _GeneralPageState();
}

class _GeneralPageState extends ConsumerState<GeneralPage> {
  bool _updating = false;

  Future<void> _update() async {
    setState(() => _updating = true);
    final updated = await runEngineCall(
      context,
      ref.read(downloadEngineProvider).update,
    );
    if (!mounted) return;
    ref.invalidate(engineVersionProvider);
    setState(() => _updating = false);
    // Already the newest version looks like nothing happened otherwise.
    if (updated) {
      showToast(
        ScaffoldMessenger.of(context),
        AppLocalizations.of(context).engineUpToDate,
        icon: FluentIcons.checkmark_circle_24_regular,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LargeTitlePage(
      title: l10n.general,
      slivers: [
        SliverList.list(
          children: [
            for (final (kind, label) in [
              (MediaKind.video, l10n.openVideoIn),
              (MediaKind.audio, l10n.openAudioIn),
            ])
              TileGroup(
                label: label,
                children: [
                  for (final external in [false, true])
                    ChoiceTile(
                      icon: external
                          ? FluentIcons.open_24_regular
                          : FluentIcons.play_circle_24_regular,
                      label: external
                          ? l10n.externalPlayer
                          : l10n.builtInPlayer,
                      selected:
                          ref.watch(externalPlayerProvider).contains(kind) ==
                          external,
                      onTap: () => ref
                          .read(externalPlayerProvider.notifier)
                          .set(kind, external: external),
                    ),
                ],
              ),
            TileGroup(
              label: l10n.subtitleSize,
              children: [
                for (final (size, label) in [
                  (SubtitleSize.small, l10n.sizeSmall),
                  (SubtitleSize.medium, l10n.sizeMedium),
                  (SubtitleSize.large, l10n.sizeLarge),
                ])
                  ChoiceTile(
                    icon: FluentIcons.text_font_size_24_regular,
                    label: label,
                    selected: ref.watch(subtitleSizeProvider) == size,
                    onTap: () =>
                        ref.read(subtitleSizeProvider.notifier).set(size),
                  ),
              ],
            ),
            const ImagesGroup(),
            TileGroup(
              label: l10n.engine,
              children: [
                SettingTile(
                  icon: FluentIcons.wrench_24_regular,
                  title: l10n.engineVersion,
                  trailing: Text(
                    ref.watch(engineVersionProvider).value ?? '…',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                SettingTile(
                  icon: FluentIcons.arrow_sync_24_regular,
                  title: l10n.updateEngine,
                  enabled: !_updating,
                  onTap: _update,
                ),
                if (_updating) const LinearProgressIndicator(),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
