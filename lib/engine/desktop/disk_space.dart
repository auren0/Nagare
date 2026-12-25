import 'dart:ffi';

import 'package:ffi/ffi.dart';

/// Bytes free for this user on the drive of [folder], or null if unknown.
int? freeBytes(String folder) {
  final query = DynamicLibrary.open('kernel32.dll')
      .lookupFunction<
        Int32 Function(
          Pointer<Utf16>,
          Pointer<Uint64>,
          Pointer<Uint64>,
          Pointer<Uint64>,
        ),
        int Function(
          Pointer<Utf16>,
          Pointer<Uint64>,
          Pointer<Uint64>,
          Pointer<Uint64>,
        )
      >('GetDiskFreeSpaceExW');
  return using((arena) {
    final free = arena<Uint64>();
    final ok = query(
      folder.replaceAll('/', r'\').toNativeUtf16(allocator: arena),
      free,
      nullptr,
      nullptr,
    );
    return ok == 0 ? null : free.value;
  });
}
