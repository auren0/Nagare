import 'dart:ffi';

import 'package:ffi/ffi.dart';

/// SHFILEOPSTRUCTW of the 64-bit shell.
final class _FileOperation extends Struct {
  external Pointer<Void> window;
  @Uint32()
  external int function;
  external Pointer<Utf16> from;
  external Pointer<Utf16> to;
  @Uint16()
  external int flags;
  @Int32()
  external int aborted;
  external Pointer<Void> nameMappings;
  external Pointer<Utf16> progressTitle;
}

const _delete = 3;
// No dialogs of its own, and into the Recycle Bin rather than gone.
const _silent = 0x4;
const _noConfirmation = 0x10;
const _allowUndo = 0x40;
const _noErrorUi = 0x400;

/// Moves [path] to the Windows Recycle Bin. False if the system refused,
/// for example because the file is open.
bool recycleFile(String path) {
  final operate = DynamicLibrary.open('shell32.dll')
      .lookupFunction<
        Int32 Function(Pointer<_FileOperation>),
        int Function(Pointer<_FileOperation>)
      >('SHFileOperationW');
  return using((arena) {
    // A list of names ends with an empty one.
    final from = '${path.replaceAll('/', r'\')}\u0000'.toNativeUtf16(
      allocator: arena,
    );
    final operation = arena<_FileOperation>();
    operation.ref
      ..window = nullptr
      ..function = _delete
      ..from = from
      ..to = nullptr
      ..flags = _silent | _noConfirmation | _allowUndo | _noErrorUi
      ..aborted = 0
      ..nameMappings = nullptr
      ..progressTitle = nullptr;
    return operate(operation) == 0 && operation.ref.aborted == 0;
  });
}
