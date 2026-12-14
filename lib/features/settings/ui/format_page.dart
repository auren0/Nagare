import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'choice_tile.dart';

class FormatPage extends ConsumerWidget {
  const FormatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(preferredHeightProvider);
    return LargeTitlePage(
      title: l10n.format,
      slivers: [
        SliverList.list(
          children: [
            for (final height in [null, ...qualityHeights])
              ChoiceTile(
                label: height == null ? l10n.bestQuality : '${height}p',
                selected: selected == height,
                onTap: () =>
                    ref.read(preferredHeightProvider.notifier).set(height),
              ),
          ],
        ),
      ],
    );
  }
}
