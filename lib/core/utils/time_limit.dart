import 'dart:async';

/// [work], or the error of [onTimeout] once [limit] has passed. While [busy]
/// (a visible first-run download) the limit starts over.
Future<T> withTimeLimit<T>(
  Future<T> work, {
  required Duration limit,
  required Object Function() onTimeout,
  bool Function()? busy,
}) {
  final result = Completer<T>();
  late Timer timer;
  void arm() => timer = Timer(limit, () {
    if (busy?.call() ?? false) return arm();
    result.completeError(onTimeout());
  });
  arm();
  work.then(
    (value) {
      timer.cancel();
      if (!result.isCompleted) result.complete(value);
    },
    onError: (Object error, StackTrace stack) {
      timer.cancel();
      if (!result.isCompleted) result.completeError(error, stack);
    },
  );
  return result.future;
}
