import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gitsawe/models/daily_gitsawe.dart';
import 'package:gitsawe/models/verse.dart';
import 'package:gitsawe/services/home_widget_service.dart';

void main() {
  test('verseOf returns null when negh msbak is empty', () {
    final reading = DailyGitsawe(
      date: '01-01',
      title: 'መስከረም ፩',
      snksar: const [],
      negh: ReadingGroup(),
      kidassie: ReadingGroup(),
    );
    expect(HomeWidgetService.verseOf(reading), isNull);
    expect(HomeWidgetService.verseOf(null), isNull);
  });

  test('buildDailyCacheJson clips long snksar and verse text', () {
    final longText = 'ሀ' * 300;
    final reading = DailyGitsawe(
      date: '05-02',
      title: 'ጥቅምት ፭',
      snksar: [SnksarEntry(amharic: longText)],
      negh: ReadingGroup(
        msbak: [
          Verse(
            text: VerseText(geez: '', amharic: longText, english: ''),
            verse: VerseReference(
              bookTitle: 'መዝሙረ ዳዊት',
              chapter: '64',
              start: '11',
              end: '12',
            ),
          ),
        ],
      ),
      kidassie: ReadingGroup(),
    );

    final decoded = jsonDecode(HomeWidgetService.buildDailyCacheJson([reading])) as List;
    expect(decoded, hasLength(1));
    final item = decoded.first as Map<String, dynamic>;
    expect(item['date'], '05-02');
    expect(item['title'], 'ጥቅምት ፭');
    expect((item['snksar'] as String).length, lessThanOrEqualTo(241));
    expect((item['verse'] as String).length, lessThanOrEqualTo(241));
    expect(item['ref'], 'መዝሙረ ዳዊት 64:11-12');
  });
}
