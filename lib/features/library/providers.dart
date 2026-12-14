import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/library_item.dart';
import '../../data/library_repository.dart';

final libraryProvider = StreamProvider<List<LibraryItem>>(
  (ref) => ref.watch(libraryRepositoryProvider).watch(),
);
