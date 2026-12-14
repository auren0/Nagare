import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engine/platform_actions.dart';

final hasCookiesProvider = FutureProvider<bool>(
  (ref) async =>
      await ref.watch(platformActionsProvider)?.hasCookies() ?? false,
);
