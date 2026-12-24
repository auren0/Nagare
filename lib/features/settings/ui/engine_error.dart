import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_dialog.dart';
import '../../../app/widgets/error_details.dart';
import '../../../engine/download_engine.dart';

/// Runs an engine call and says what went wrong; true if nothing did.
Future<bool> runEngineCall(
  BuildContext context,
  Future<Object?> Function() call,
) async {
  try {
    await call();
    return true;
  } on EngineException catch (e) {
    if (context.mounted) await showEngineError(context, e.message);
    return false;
  }
}

Future<void> showEngineError(BuildContext context, String error) =>
    showAppDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(child: ErrorDetails(error)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
