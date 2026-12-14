import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/queue/providers.dart';
import '../l10n/app_localizations.dart';

const wideLayoutWidth = 720.0;

/// Bottom bar on narrow screens, navigation rail on wide ones.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(activeCountProvider);
    Widget badge(IconData icon) => Badge.count(
      count: active,
      isLabelVisible: active > 0,
      child: Icon(icon),
    );
    final destinations = [
      (const Icon(FluentIcons.video_clip_multiple_24_regular), l10n.navLibrary),
      (badge(FluentIcons.arrow_download_24_regular), l10n.navQueue),
      (const Icon(FluentIcons.settings_24_regular), l10n.navSettings),
    ];

    if (MediaQuery.sizeOf(context).width >= wideLayoutWidth) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _go,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final (icon, label) in destinations)
                    NavigationRailDestination(icon: icon, label: Text(label)),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: shell),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: _go,
        destinations: [
          for (final (icon, label) in destinations)
            NavigationDestination(icon: icon, label: label),
        ],
      ),
    );
  }
}
