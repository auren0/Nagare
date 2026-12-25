import '../../core/models/media.dart';
import '../direct/file_probe.dart';
import '../direct/web_client.dart';
import '../download_engine.dart';
import 'resolver.dart';

/// A link to a file of any type, downloaded as it is.
class FileStep implements Resolver {
  FileStep(this.web);

  final WebClient web;
  WebSession? _session;

  @override
  ResolveStep get step => ResolveStep.file;

  @override
  bool applies(ResolveContext context) => true;

  @override
  Future<ProbeResult?> resolve(ResolveContext context) async {
    final session = await web.open();
    _session = session;
    try {
      final file = await probeFile(session, context.url);
      // Known now to be a file or a page; the page scan needs to know.
      if (file != null) context.fileExtension ??= extensionOf(file.name);
      return file;
    } on EngineException {
      rethrow;
    } on Object catch (e) {
      throw EngineException(webError(e));
    } finally {
      session.close();
    }
  }

  @override
  Future<void> cancel() async => _session?.close();
}
