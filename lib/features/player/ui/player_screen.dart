import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/library_repository.dart';
import '../../../l10n/app_localizations.dart';

/// Placeholder until stage 4.
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = ref.watch(libraryRepositoryProvider).byId(itemId);
    return Scaffold(
      appBar: AppBar(title: Text(item?.title ?? l10n.notFound)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.play_circle_outline, size: 72),
            const SizedBox(height: 12),
            Text(l10n.playerStub),
          ],
        ),
      ),
    );
  }
}
