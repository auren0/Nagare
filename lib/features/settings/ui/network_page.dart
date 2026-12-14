import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../engine/platform_actions.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'engine_error.dart';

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
            ListTile(
              contentPadding: const EdgeInsets.only(left: 24, right: 12),
              title: Text(l10n.cookies),
              subtitle: Text(
                cookies ? l10n.cookiesImported : l10n.cookiesMissing,
              ),
              trailing: actions == null
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l10n.cookiesImport,
                          icon: const Icon(FluentIcons.folder_open_24_regular),
                          onPressed: () => change(actions.importCookies),
                        ),
                        IconButton(
                          tooltip: l10n.remove,
                          icon: const Icon(FluentIcons.delete_24_regular),
                          onPressed: cookies
                              ? () => change(actions.deleteCookies)
                              : null,
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ],
    );
  }
}
