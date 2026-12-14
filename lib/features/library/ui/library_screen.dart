import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../add_link/ui/add_link_bar.dart';
import '../providers.dart';
import 'library_card.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(libraryProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navLibrary)),
      body: Column(
        children: [
          Expanded(
            child: items.isEmpty
                ? Center(child: Text(l10n.libraryEmpty))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 420,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.3,
                        ),
                    itemCount: items.length,
                    itemBuilder: (context, i) => LibraryCard(item: items[i]),
                  ),
          ),
          const AddLinkBar(),
        ],
      ),
    );
  }
}
