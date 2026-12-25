import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../app/widgets/tile_group.dart';
import '../../../engine/platform_actions.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'engine_error.dart';
import 'setting_tile.dart';

class NetworkPage extends ConsumerWidget {
  const NetworkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.watch(platformActionsProvider);
    final cookies = ref.watch(hasCookiesProvider).value ?? false;
    Future<void> change(Future<Object?> Function() call) async {
      await runEngineCall(context, call);
      if (context.mounted) ref.invalidate(hasCookiesProvider);
    }

    return LargeTitlePage(
      title: l10n.network,
      slivers: [
        SliverList.list(
          children: [
            TileGroup(
              children: [
                SettingTile(
                  icon: FluentIcons.cookies_24_regular,
                  title: l10n.cookies,
                  description: cookies
                      ? l10n.cookiesImported
                      : l10n.cookiesMissing,
                ),
                if (actions != null) ...[
                  SettingTile(
                    icon: FluentIcons.folder_open_24_regular,
                    title: l10n.cookiesImport,
                    description: l10n.cookiesWarning,
                    onTap: () => change(actions.importCookies),
                  ),
                  SettingTile(
                    icon: FluentIcons.delete_24_regular,
                    title: l10n.remove,
                    enabled: cookies,
                    onTap: () => change(actions.deleteCookies),
                  ),
                ],
              ],
            ),
          ],
        ),
      ],
    );
  }
}
