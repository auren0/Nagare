import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/download_engine.dart';
import '../../../engine/engine_provider.dart';
import '../../../engine/platform_actions.dart';
import '../../../l10n/app_localizations.dart';
import '../../library/providers.dart';
import '../../settings/providers.dart';
import '../providers.dart';

/// Engine checks for debug builds. Engine errors are shown as they are.
class DebugScreen extends ConsumerStatefulWidget {
  const DebugScreen({super.key});

  @override
  ConsumerState<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends ConsumerState<DebugScreen> {
  bool _updating = false;

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on EngineException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _update() async {
    setState(() => _updating = true);
    await _run(ref.read(downloadEngineProvider).update);
    if (!mounted) return;
    ref.invalidate(engineVersionProvider);
    setState(() => _updating = false);
  }

  Future<void> _changeCookies(Future<Object?> Function() change) async {
    await _run(change);
    if (mounted) ref.invalidate(hasCookiesProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.watch(platformActionsProvider);
    final cookies = ref.watch(hasCookiesProvider).value ?? false;
    final items = ref.watch(libraryProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.debug)),
      body: ListView(
        children: [
          ListTile(
            title: Text(l10n.engineVersion),
            subtitle: Text(ref.watch(engineVersionProvider).value ?? '…'),
            trailing: FilledButton(
              onPressed: _updating ? null : _update,
              child: Text(l10n.updateEngine),
            ),
          ),
          if (actions != null) ...[
            ListTile(
              title: Text(l10n.cookies),
              subtitle: Text(
                cookies ? l10n.cookiesImported : l10n.cookiesMissing,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l10n.cookiesImport,
                    icon: const Icon(FluentIcons.folder_open_24_regular),
                    onPressed: () => _changeCookies(actions.importCookies),
                  ),
                  IconButton(
                    tooltip: l10n.remove,
                    icon: const Icon(FluentIcons.delete_24_regular),
                    onPressed: cookies
                        ? () => _changeCookies(actions.deleteCookies)
                        : null,
                  ),
                ],
              ),
            ),
            const Divider(),
            for (final item in items)
              if (item.path case final path?)
                ListTile(
                  title: Text(item.title),
                  subtitle: Text(path),
                  trailing: IconButton(
                    tooltip: l10n.openFile,
                    icon: const Icon(FluentIcons.open_24_regular),
                    onPressed: () => _run(() => actions.openFile(path)),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
