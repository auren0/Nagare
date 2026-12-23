import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nagare/core/utils/title.dart';
import 'package:nagare/engine/gallerydl/gallery_parser.dart';
import 'package:nagare/engine/ytdlp/probe_parser.dart';

const _pin = 'https://www.pinterest.com/pin/659284832975865094/';

void main() {
  test('a GIF pin whose title is a file hash gets a readable one', () {
    // What yt-dlp really answers for this pin: the generic extractor on GIPHY.
    final json = {
      'id': 'd9b29fdd541404f5df42c52362dca5bf',
      'title': 'd9b29fdd541404f5df42c52362dca5bf',
      'uploader': 'GIPHY',
      'ext': 'gif',
    };
    expect(parseProbe(_pin, jsonEncode(json)).title, 'GIPHY · Pinterest');
    json.remove('uploader');
    expect(parseProbe(_pin, jsonEncode(json)).title, 'Pinterest GIF');
  });

  test('ids and bare symbols are not titles', () {
    for (final title in [
      null,
      '  ',
      '???',
      '✨✨',
      '659284832975865094',
      'd9b29fdd-5414-04f5-df42-c52362dca5bf',
    ]) {
      expect(readableTitle(title), isNull, reason: '$title');
    }
    expect(readableTitle('dQw4w9WgXcQ', id: 'dQw4w9WgXcQ'), isNull);
    for (final title in ['1984', 'Кот', '猫', 'holiday', 'Cat 🐈']) {
      expect(readableTitle(title, id: title), title);
    }
  });

  test('pictures without a readable title are named the same way', () {
    final set = parseGallery(
      _pin,
      jsonEncode([
        [
          3,
          'https://i.test/a.gif',
          {'extension': 'gif', 'title': '✨', 'id': '659284832975865094'},
        ],
      ]),
    );
    expect(set.title, 'Pinterest GIF');
  });
}
