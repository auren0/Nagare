import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../engine/engine_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'engine_error.dart';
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
    await runEngineCall(context, ref.read(downloadEngineProvider).update);
    if (!mounted) return;
    ref.invalidate(engineVersionProvider);
    setState(() => _updating = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LargeTitlePage(
      title: l10n.general,
      slivers: [
        SliverList.list(
          children: [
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
