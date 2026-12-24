import 'package:material_ui/material_ui.dart';

/// How long a transition takes: nothing if the system removes animations.
Duration motion(BuildContext context, [int milliseconds = 240]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);
