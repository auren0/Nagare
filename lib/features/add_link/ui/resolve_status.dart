import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/motion.dart';
import '../../../engine/resolver/resolver.dart';
import '../../../l10n/app_localizations.dart';

/// What is being tried to read the link; what failed stays listed above.
class ResolveStatus extends StatelessWidget {
  const ResolveStatus(this.steps, {super.key});

  final List<ResolveStep> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AnimatedSize(
      duration: motion(context),
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          if (steps.isEmpty)
            Text(l10n.preparing, textAlign: TextAlign.center),
          for (final (i, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(
                    i == steps.length - 1
                        ? FluentIcons.search_20_regular
                        : FluentIcons.dismiss_20_regular,
                    size: 18,
                    color: i == steps.length - 1
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      switch (step) {
                        ResolveStep.media => l10n.stepMedia,
                        ResolveStep.pictures => l10n.stepPictures,
                        ResolveStep.file => l10n.stepFile,
                        ResolveStep.page => l10n.stepPage,
                      },
                      style: i == steps.length - 1
                          ? null
                          : theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
