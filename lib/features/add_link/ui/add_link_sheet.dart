import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../engine/download_engine.dart';
import '../../../l10n/app_localizations.dart';
import '../providers.dart';
import 'download_options.dart';

class AddLinkSheet extends ConsumerStatefulWidget {
  const AddLinkSheet({super.key});

  @override
  ConsumerState<AddLinkSheet> createState() => _AddLinkSheetState();
}

class _AddLinkSheetState extends ConsumerState<AddLinkSheet> {
  final _controller = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || data?.text == null) return;
    _controller.text = data!.text!.trim();
  }

  void _find() {
    final url = _controller.text.trim();
    setState(() => _invalid = !isWebLink(url));
    if (!_invalid) ref.read(probeProvider.notifier).probe(url);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final probe = ref.watch(probeProvider);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _controller,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onSubmitted: (_) => _find(),
            decoration: InputDecoration(
              hintText: l10n.addLinkHint,
              errorText: _invalid ? l10n.invalidLink : null,
              suffixIcon: IconButton(
                tooltip: l10n.paste,
                icon: const Icon(FluentIcons.clipboard_paste_24_regular),
                onPressed: _paste,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: probe.isLoading ? null : _find,
            child: Text(probe.isLoading ? l10n.preparing : l10n.find),
          ),
          const SizedBox(height: 12),
          if (probe.isLoading)
            const LinearProgressIndicator()
          else if (probe.hasError)
            Text(
              [
                l10n.probeFailed,
                if (probe.error case EngineException(:final message)) message,
              ].join('\n'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            )
          else if (probe.value case final result?)
            DownloadOptions(key: ValueKey(result.url), result: result),
        ],
      ),
    );
  }
}
