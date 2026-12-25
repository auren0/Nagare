import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/models/media.dart';
import 'package:nagare/core/utils/file_name.dart';

void main() {
  test('no name leaves its folder', () {
    expect(safeFileName('../../etc/passwd'), 'passwd');
    expect(safeFileName(r'..\..\Windows\notepad.exe'), 'notepad.exe');
    expect(safeFileName(r'C:\a.txt'), 'a.txt');
    expect(safeFileName('..'), 'file');
    expect(safeFileName(' . '), 'file');
    expect(safeFileName('', fallback: 'host.com'), 'host.com');
    expect(safeFileName('a/b/'), 'b');
  });

  test('characters and names no system takes', () {
    expect(safeFileName('a<b>:c"d|e?f*.pdf'), 'a_b__c_d_e_f_.pdf');
    expect(safeFileName('a\u0000b\nc.txt'), 'a_b_c.txt');
    expect(safeFileName('report.pdf. . '), 'report.pdf');
    expect(safeFileName('.hidden'), 'hidden');
    for (final name in [
      'CON',
      'con.txt',
      'Nul',
      'com1.zip',
      'LPT9',
      'AUX .x',
    ]) {
      expect(safeFileName(name), '_$name'.trim(), reason: name);
    }
    expect(safeFileName('console.txt'), 'console.txt');
  });

  test('direction marks cannot disguise a program', () {
    final name = safeFileName('invoice\u202efdp.exe');
    expect(name, 'invoicefdp.exe');
    expect(isRiskyName(name), isTrue);
  });

  test('long names keep their extension', () {
    final latin = safeFileName('${'a' * 300}.tar.gz');
    expect(latin.length, 140);
    expect(latin.endsWith('.gz'), isTrue);
    final cyrillic = safeFileName('${'я' * 300}.pdf');
    expect(cyrillic.length, lessThanOrEqualTo(112));
    expect(cyrillic.endsWith('.pdf'), isTrue);
  });

  test('programs, installers and scripts are risky', () {
    for (final type in [
      'exe',
      'msi',
      'apk',
      'bat',
      'ps1',
      'sh',
      'jar',
      'scr',
    ]) {
      expect(isRiskyName('Setup.${type.toUpperCase()}'), isTrue, reason: type);
    }
    // Windows ignores what trails the name.
    expect(isRiskyName('a.exe. '), isTrue);
    expect(isRiskyName('a.pdf'), isFalse);
    expect(isRiskyName('exe'), isFalse);
  });

  test('the name a server asks for', () {
    expect(dispositionFileName('attachment; filename="a b.zip"'), 'a b.zip');
    expect(dispositionFileName('attachment; filename=a.zip; size=3'), 'a.zip');
    expect(
      dispositionFileName(
        "attachment; filename=x.pdf; filename*=UTF-8''%e2%82%ac+1.pdf",
      ),
      '€+1.pdf',
    );
    expect(dispositionFileName('inline'), isNull);
    expect(dispositionFileName(null), isNull);
  });

  test('the library kind follows the name', () {
    expect(kindForName('a.MP4'), MediaKind.video);
    expect(kindForName('a.mp3'), MediaKind.audio);
    expect(kindForName('a.png'), MediaKind.image);
    expect(kindForName('a.pdf'), MediaKind.file);
    expect(kindForName('mp4'), MediaKind.file);
    expect(kindForName('index.ts'), MediaKind.file);
    expect(kindForName('a.ts', contentType: 'video/mp2t'), MediaKind.video);
  });
}
