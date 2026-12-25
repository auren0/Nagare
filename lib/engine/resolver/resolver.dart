import 'dart:async';

import '../../core/models/media.dart';
import '../../core/utils/error_kind.dart';
import '../../core/utils/time_limit.dart';
import '../../core/utils/web_url.dart';
import '../download_engine.dart';

/// The ways to read a link, in the order they are tried.
enum ResolveStep { media, pictures, file, page }

/// What the steps know about a link; earlier ones tell the later ones.
class ResolveContext {
  ResolveContext(this.url, {this.kind = MediaKind.video});

  final String url;

  /// What the user asked for.
  final MediaKind kind;

  /// Set once the link is known to be a plain file with this extension.
  String? fileExtension;

  /// Used if no later step does better.
  ProbeResult? fallback;
}

abstract interface class Resolver {
  ResolveStep get step;

  bool applies(ResolveContext context);

  /// Null if this step has nothing to say about the link. Throws
  /// [EngineException] if it failed.
  Future<ProbeResult?> resolve(ResolveContext context);

  Future<void> cancel();
}

/// No step could read the link. [message] is the raw log of all of them.
class ResolveException extends EngineException {
  const ResolveException(super.message, this.kind);

  /// What to tell the user.
  final ErrorKind kind;
}

/// Which of the steps' errors explains best why nothing worked.
const _priority = [
  ErrorKind.drm,
  ErrorKind.ageRestricted,
  ErrorKind.geoBlocked,
  ErrorKind.loginRequired,
  ErrorKind.tooManyRequests,
  ErrorKind.badCookies,
  ErrorKind.noSpace,
  ErrorKind.network,
  ErrorKind.probeTimeout,
  ErrorKind.unavailable,
  ErrorKind.forbidden,
  ErrorKind.notStarted,
  ErrorKind.nothingFound,
  ErrorKind.noMedia,
  ErrorKind.noPictures,
  ErrorKind.unsupported,
];

const _names = {
  ResolveStep.media: 'yt-dlp',
  ResolveStep.pictures: 'gallery-dl',
  ResolveStep.file: 'HTTP',
  ResolveStep.page: 'Page scan',
};

/// Asks one resolver after the other until one has an answer.
class ResolverChain {
  ResolverChain(
    this.resolvers, {
    required this.limit,
    this.busy,
    this.onStep,
  });

  final List<Resolver> resolvers;

  /// For each step.
  final Duration limit;

  /// True while a first-run download is under way; the limit waits for it.
  final bool Function()? busy;
  final void Function(ResolveStep)? onStep;

  Resolver? _current;
  var _cancelled = false;

  Future<ProbeResult> resolve(ResolveContext context) async {
    if (!isWebLink(context.url)) {
      throw const ResolveException(
        'Unsupported URL: only http and https links are opened',
        ErrorKind.unsupported,
      );
    }
    final errors = <(ResolveStep, String)>[];
    var protected = false;
    for (final resolver in resolvers) {
      if (_cancelled) break;
      if (!resolver.applies(context)) continue;
      _current = resolver;
      onStep?.call(resolver.step);
      try {
        final result = await withTimeLimit(
          resolver.resolve(context),
          limit: limit,
          busy: busy,
          onTimeout: () {
            _stop(resolver);
            return const EngineException(probeTimeoutError);
          },
        );
        if (result != null && !_cancelled) return result;
      } on EngineException catch (e) {
        errors.add((resolver.step, e.message));
        // Copy protection is final: nothing else is tried.
        protected = classifyError(e.message) == ErrorKind.drm;
        if (protected) break;
      } on Object catch (e) {
        errors.add((resolver.step, '$e'));
      }
    }
    if (_cancelled) throw const EngineException('Cancelled');
    if (context.fallback case final fallback? when !protected) return fallback;
    throw _failure(errors);
  }

  void cancel() {
    _cancelled = true;
    if (_current case final resolver?) _stop(resolver);
  }

  static void _stop(Resolver resolver) =>
      unawaited(resolver.cancel().onError((_, _) {}));

  static ResolveException _failure(List<(ResolveStep, String)> errors) {
    if (errors.isEmpty) {
      return const ResolveException(
        'Nothing to download was found',
        ErrorKind.nothingFound,
      );
    }
    final kinds = {for (final (_, message) in errors) classifyError(message)};
    return ResolveException(
      errors.map((e) => '${_names[e.$1]}: ${e.$2}').join('\n'),
      _priority.firstWhere(kinds.contains, orElse: () => ErrorKind.unknown),
    );
  }
}
