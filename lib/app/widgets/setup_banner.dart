import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../engine/engine_provider.dart';
import '../../l10n/app_localizations.dart';

/// Progress of the first-run download; takes no space when there is none.
class SetupBanner extends ConsumerWidget {
  const SetupBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(engineSetupProvider);
    if (setup == null) return const SizedBox.shrink();
    return ValueListenableBuilder(
      valueListenable: setup,
      builder: (context, value, _) {
        if (value == null) return const SizedBox.shrink();
        final fraction = value.fraction;
        final percent = fraction == null ? '' : '${(fraction * 100).floor()}%';
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppLocalizations.of(
                  context,
                ).setupDownloading(value.component, percent),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: fraction),
            ],
          ),
        );
      },
    );
  }
}
