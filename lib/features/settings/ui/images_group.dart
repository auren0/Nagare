import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/setup_banner.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../engine/engine_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'engine_error.dart';
import 'setting_tile.dart';

/// The switch for picture links and, once on, the update of gallery-dl.
class ImagesGroup extends ConsumerStatefulWidget {
  const ImagesGroup({super.key});

  @override
  ConsumerState<ImagesGroup> createState() => _ImagesGroupState();
}

class _ImagesGroupState extends ConsumerState<ImagesGroup> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() call) async {
    setState(() => _busy = true);
    await runEngineCall(context, call);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final engine = ref.watch(imageEngineProvider);
    if (engine == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final enabled = ref.watch(imagesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TileGroup(
          label: l10n.imagesAndGifs,
          children: [
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              secondary: const TileIcon(FluentIcons.image_24_regular),
              title: Text(l10n.imagesSwitch),
              subtitle: Text(
                l10n.imagesDescription(l10n.sizeMb('${engine.megabytes}')),
              ),
              value: enabled,
              onChanged: _busy
                  ? null
                  : (value) => _run(
                      () => ref.read(imagesProvider.notifier).set(value),
                    ),
            ),
            if (enabled)
              SettingTile(
                icon: FluentIcons.arrow_sync_24_regular,
                title: l10n.updateGalleryDl,
                enabled: !_busy,
                onTap: () => _run(engine.update),
              ),
            if (_busy) const LinearProgressIndicator(),
          ],
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SetupBanner(),
        ),
      ],
    );
  }
}
