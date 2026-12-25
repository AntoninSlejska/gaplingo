import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _csvPath = 'docs/play-store/store-listing-translations.csv';
const _listingEnPath = 'docs/play-store/listing-en.md';
const _listingDePath = 'docs/play-store/listing-de.md';

const _expectedHeader = [
  'Language',
  'Locale',
  'App name',
  'Short description',
  'Full description',
];

const _requiredLocales = [
  // Core / Existing
  'en-US',
  'de-DE',
  'cs-CZ',
  // Western & Southern Europe + Americas
  'es-ES',
  'es-419',
  'fr-FR',
  'pt-BR',
  'pt-PT',
  'it-IT',
  'nl-NL',
  'el-GR',
  // Central, Eastern & Northern Europe
  'pl-PL',
  'sk',
  'uk',
  'ru-RU',
  'hu-HU',
  'ro',
  'hr',
  'bg',
  'sl',
  'sr',
  'sv-SE',
  'da-DK',
  'no-NO',
  'fi-FI',
  // Middle East & Eurasia
  'tr-TR',
  'ar',
  'iw-IL',
  // East Asia
  'ja-JP',
  'ko-KR',
  'zh-CN',
  'zh-TW',
  // South & Southeast Asia
  'hi-IN',
  'bn-BD',
  'id',
  'vi',
  'th',
  'fil',
  'ms',
];

List<List<String>> _parseCsv(String input) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;
  var i = 0;

  while (i < input.length) {
    final ch = input[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < input.length && input[i + 1] == '"') {
          field.write('"');
          i += 2;
          continue;
        }
        inQuotes = false;
        i++;
        continue;
      }
      if (ch == '\r' && i + 1 < input.length && input[i + 1] == '\n') {
        field.write('\n');
        i += 2;
        continue;
      }
      field.write(ch);
      i++;
      continue;
    }

    if (ch == '"') {
      inQuotes = true;
      i++;
    } else if (ch == ',') {
      row.add(field.toString());
      field.clear();
      i++;
    } else if (ch == '\r' && i + 1 < input.length && input[i + 1] == '\n') {
      row.add(field.toString());
      field.clear();
      rows.add(row);
      row = <String>[];
      i += 2;
    } else if (ch == '\n') {
      row.add(field.toString());
      field.clear();
      rows.add(row);
      row = <String>[];
      i++;
    } else {
      field.write(ch);
      i++;
    }
  }

  if (inQuotes) {
    throw const FormatException('Unclosed quote in CSV input');
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    rows.add(row);
  }

  return rows;
}

bool _containsEmoji(String text) {
  for (final rune in text.runes) {
    if ((rune >= 0x1F300 && rune <= 0x1FAFF) ||
        (rune >= 0x2600 && rune <= 0x27BF)) {
      return true;
    }
  }
  return false;
}

String _extractMarkdownSection(String markdown, String headingPrefix) {
  final lines = markdown.split('\n');
  final startIndex = lines.indexWhere((line) => line.startsWith(headingPrefix));
  if (startIndex == -1) {
    fail('Section "$headingPrefix" not found in markdown');
  }

  final buffer = <String>[];
  for (var i = startIndex + 1; i < lines.length; i++) {
    if (lines[i].startsWith('## ')) {
      break;
    }
    buffer.add(lines[i]);
  }
  return buffer.join('\n').trim();
}

void main() {
  group('Google Play Store listing translations', () {
    test('CSV exists, is valid UTF-8, uses LF endings, and ends with newline', () {
      final file = File(_csvPath);
      expect(file.existsSync(), isTrue, reason: 'Missing $_csvPath');

      final content = file.readAsStringSync();
      expect(content.startsWith('\uFEFF'), isFalse, reason: 'CSV must not have a UTF-8 BOM');
      expect(content.contains('\r'), isFalse, reason: 'CSV must use LF line endings');
      expect(content.endsWith('\n'), isTrue, reason: 'CSV must end with POSIX newline');
      expect(content.endsWith('\n\n'), isFalse, reason: 'CSV must end with a single newline');
    });

    test('CSV has expected header, 5 non-empty columns per row, and unique locales', () {
      final rows = _parseCsv(File(_csvPath).readAsStringSync());
      expect(rows.length, greaterThan(1));
      expect(rows.first, equals(_expectedHeader));

      final seenLocales = <String>{};
      for (var i = 1; i < rows.length; i++) {
        final row = rows[i];
        expect(row.length, equals(5), reason: 'Row $i has ${row.length} columns');
        for (var col = 0; col < row.length; col++) {
          expect(
            row[col].trim(),
            isNotEmpty,
            reason: 'Row $i column "${_expectedHeader[col]}" is empty',
          );
        }
        final locale = row[1];
        expect(
          seenLocales.add(locale),
          isTrue,
          reason: 'Duplicate locale "$locale" at row $i',
        );
      }
    });

    test('CSV includes all 39 required global Google Play locales', () {
      final rows = _parseCsv(File(_csvPath).readAsStringSync());
      final locales = rows.skip(1).map((row) => row[1]).toSet();

      final missing = _requiredLocales.where((loc) => !locales.contains(loc)).toList();
      expect(missing, isEmpty, reason: 'Missing locales: ${missing.join(', ')}');
      expect(locales.length, greaterThanOrEqualTo(39));
    });

    test('every row satisfies Google Play character limits and content rules', () {
      final rows = _parseCsv(File(_csvPath).readAsStringSync());
      final placeholderPattern = RegExp(r'\b(TODO|TBD|FIXME)\b');

      for (final row in rows.skip(1)) {
        final locale = row[1];
        final appName = row[2];
        final shortDesc = row[3];
        final fullDesc = row[4];

        expect(appName, equals('GapLingo'), reason: '[$locale] App name must be GapLingo');
        expect(appName.length, lessThanOrEqualTo(30), reason: '[$locale] App name too long');
        expect(appName.runes.length, lessThanOrEqualTo(30), reason: '[$locale] App name runes too long');

        expect(shortDesc.length, lessThanOrEqualTo(80), reason: '[$locale] Short description length ${shortDesc.length} > 80: "$shortDesc"');
        expect(shortDesc.runes.length, lessThanOrEqualTo(80), reason: '[$locale] Short description runes ${shortDesc.runes.length} > 80: "$shortDesc"');

        expect(fullDesc.length, greaterThanOrEqualTo(400), reason: '[$locale] Full description too short (${fullDesc.length})');
        expect(fullDesc.length, lessThanOrEqualTo(4000), reason: '[$locale] Full description too long (${fullDesc.length})');
        expect(fullDesc.runes.length, lessThanOrEqualTo(4000), reason: '[$locale] Full description runes too long (${fullDesc.runes.length})');

        for (final token in const ['GapLingo', 'A1', 'C2', 'JSON', 'MIT']) {
          expect(fullDesc.contains(token), isTrue, reason: '[$locale] Full description missing "$token"');
        }

        final combined = '$appName\n$shortDesc\n$fullDesc';
        expect(placeholderPattern.hasMatch(combined), isFalse, reason: '[$locale] Contains placeholder text');
        expect(_containsEmoji(combined), isFalse, reason: '[$locale] Contains emoji or pictorial symbol');
        expect(combined.contains('\u2014'), isFalse, reason: '[$locale] Contains em-dash');
      }
    });

    test('listing-en.md and listing-de.md match CSV en-US and de-DE entries', () {
      final rows = _parseCsv(File(_csvPath).readAsStringSync());
      final byLocale = {for (final row in rows.skip(1)) row[1]: row};

      final enRow = byLocale['en-US'];
      expect(enRow, isNotNull);
      final enMd = File(_listingEnPath).readAsStringSync();
      expect(
        _extractMarkdownSection(enMd, '## Short Description'),
        equals(enRow![3]),
      );
      expect(
        _extractMarkdownSection(enMd, '## Full Description'),
        equals(enRow[4]),
      );

      final deRow = byLocale['de-DE'];
      expect(deRow, isNotNull);
      final deMd = File(_listingDePath).readAsStringSync();
      expect(
        _extractMarkdownSection(deMd, '## Kurzbeschreibung'),
        equals(deRow![3]),
      );
      expect(
        _extractMarkdownSection(deMd, '## Vollständige Beschreibung'),
        equals(deRow[4]),
      );
    });
  });
}
