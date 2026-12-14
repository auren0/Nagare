import 'package:material_ui/material_ui.dart';

import '../../../engine/download_engine.dart';

/// Runs an engine call and shows its error as it is.
Future<void> runEngineCall(
  BuildContext context,
  Future<Object?> Function() call,
) async {
  try {
    await call();
  } on EngineException catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(e.message)));
  }
}
