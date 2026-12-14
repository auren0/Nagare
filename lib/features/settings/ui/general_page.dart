import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/large_title_page.dart';
import '../../../engine/engine_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'engine_error.dart';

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
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(l10n.engineVersion),
              subtitle: Text(ref.watch(engineVersionProvider).value ?? '…'),
              trailing: FilledButton.tonal(
                onPressed: _updating ? null : _update,
                child: Text(l10n.updateEngine),
              ),
            ),
            if (_updating) const LinearProgressIndicator(),
          ],
        ),
      ],
    );
  }
}
