import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/domain/models/exercise_config.dart';
import 'package:gaplingo/features/share/domain/share_payload.dart';

void main() {
  group('ShareCodec and SharedExercisePayload', () {
    test('encodes and decodes single exercise with full config round-trip', () {
      const payload = SharedExercisePayload(
        languageCode: 'de',
        title: 'Der Spaziergang',
        body: 'Am Morgen ging der Mann durch den Park.\n\nDie Sonne schien.',
        cefrLevel: 'A2',
        author: 'Max',
        license: 'CC BY-SA 4.0',
        sourceName: 'Shared Note',
        config: SharedExerciseConfig(
          exerciseType: 'prepositions',
          inputMode: 'wordBank',
          density: 'full',
          paragraphsPerPart: 2,
          instantFeedback: false,
          caseSensitive: true,
          partIndex: 1,
        ),
      );

      final encoded = ShareCodec.encodeExercise(payload);
      expect(encoded, isNotEmpty);
      expect(encoded.contains('+'), isFalse);
      expect(encoded.contains('/'), isFalse);
      expect(encoded.contains(' '), isFalse);

      final decoded = ShareCodec.decodeExercise(encoded);
      expect(decoded.languageCode, 'de');
      expect(decoded.title, 'Der Spaziergang');
      expect(decoded.body, payload.body);
      expect(decoded.cefrLevel, 'A2');
      expect(decoded.author, 'Max');
      expect(decoded.license, 'CC BY-SA 4.0');
      expect(decoded.sourceName, 'Shared Note');
      expect(decoded.config, isNotNull);
      expect(decoded.config!.exerciseType, 'prepositions');
      expect(decoded.config!.inputMode, 'wordBank');
      expect(decoded.config!.density, 'full');
      expect(decoded.config!.paragraphsPerPart, 2);
      expect(decoded.config!.instantFeedback, isFalse);
      expect(decoded.config!.caseSensitive, isTrue);
      expect(decoded.config!.partIndex, 1);

      final exerciseConfig = decoded.config!.toExerciseConfig(
        const ExerciseConfig(type: ExerciseType.articles),
      );
      expect(exerciseConfig.type, ExerciseType.prepositions);
      expect(exerciseConfig.inputMode, ClozeInputMode.wordBank);
      expect(exerciseConfig.density, GapDensity.full);
      expect(exerciseConfig.instantFeedback, isFalse);
      expect(exerciseConfig.caseSensitive, isTrue);
      expect(exerciseConfig.partIndex, 1);
    });

    test('throws FormatException on invalid encoded data', () {
      expect(
        () => ShareCodec.decodeExercise('not-valid-gzip-data!!!'),
        throwsFormatException,
      );
    });

    test('throws FormatException when required fields are missing', () {
      final invalidJson = jsonEncode({
        'v': 1,
        'kind': 'exercise',
        'languageCode': 'de',
        'title': '',
        'body': 'Hello',
      });
      expect(
        () => SharedExercisePayload.fromJson(
          jsonDecode(invalidJson) as Map<String, dynamic>,
        ),
        throwsFormatException,
      );
    });

    test('builds and parses exercise and gist share URLs', () {
      const payload = SharedExercisePayload(
        languageCode: 'en',
        title: 'Short Story',
        body: 'Once upon a time in a quiet village.',
      );
      final url = ShareCodec.buildExerciseShareUrl(payload);
      expect(url, startsWith('https://www.slejska.eu/gaplingo/#/share?d='));

      final refFromUrl = ShareCodec.parseShareInput(url);
      expect(refFromUrl, isNotNull);
      expect(refFromUrl!.kind, ShareReferenceKind.exerciseData);
      final decoded = ShareCodec.decodeExercise(refFromUrl.value);
      expect(decoded.title, 'Short Story');

      const gistId = '0123456789abcdef0123456789abcdef';
      final gistShareUrl = ShareCodec.buildGistShareUrl(gistId);
      expect(
        gistShareUrl,
        'https://www.slejska.eu/gaplingo/#/share?gist=$gistId',
      );

      final refFromGistShare = ShareCodec.parseShareInput(gistShareUrl);
      expect(refFromGistShare?.kind, ShareReferenceKind.gistId);
      expect(refFromGistShare?.value, gistId);

      final refFromGithubGist = ShareCodec.parseShareInput(
        'https://gist.github.com/AntoninSlejska/$gistId',
      );
      expect(refFromGithubGist?.kind, ShareReferenceKind.gistId);
      expect(refFromGithubGist?.value, gistId);

      final refFromRawId = ShareCodec.parseShareInput(gistId);
      expect(refFromRawId?.kind, ShareReferenceKind.gistId);
      expect(refFromRawId?.value, gistId);

      expect(ShareCodec.parseShareInput('   '), isNull);
    });

    test('rejects invalid gist IDs, unanchored hosts, and oversized payloads',
        () {
      expect(
        ShareCodec.parseShareInput(
          'https://www.slejska.eu/gaplingo/#/share?gist=../../users/octocat',
        ),
        isNull,
      );
      expect(
        ShareCodec.parseShareInput(
          'https://evil.example/?next=https://gist.github.com/user/0123456789abcdef0123456789abcdef',
        ),
        isNull,
      );
      expect(
        ShareCodec.parseShareInput('{not valid json'),
        isNull,
      );
      expect(
        () => ShareCodec.decodeExercise(
          'a' * (ShareCodec.maxEncodedExerciseChars + 1),
        ),
        throwsFormatException,
      );
    });

    test('normalizes uppercase languageCode and rejects invalid codes', () {
      final normalized = SharedExercisePayload.fromJson({
        'v': 1,
        'kind': 'exercise',
        'languageCode': ' DE ',
        'title': 'Hallo',
        'body': 'Guten Tag.',
      });
      expect(normalized.languageCode, 'de');

      expect(
        () => SharedExercisePayload.fromJson({
          'v': 1,
          'kind': 'exercise',
          'languageCode': 'x',
          'title': 'Bad',
          'body': 'Text',
        }),
        throwsFormatException,
      );
      expect(
        () => SharedExercisePayload.fromJson({
          'v': 1,
          'kind': 'exercise',
          'languageCode': 'toolonglanguagecode',
          'title': 'Bad',
          'body': 'Text',
        }),
        throwsFormatException,
      );
    });
  });

  group('SharedCollectionPayload', () {
    test('serializes and deserializes collection with items and configs', () {
      const collection = SharedCollectionPayload(
        languageCode: 'de',
        title: 'Short Stories',
        description: 'A curated set of German texts.',
        author: 'Antonin',
        license: 'CC0',
        config: SharedExerciseConfig(
          exerciseType: 'articles',
          inputMode: 'multipleChoice',
          density: 'standard',
          paragraphsPerPart: 3,
          instantFeedback: true,
          caseSensitive: false,
        ),
        items: [
          SharedCollectionItem(
            chapterOrder: 0,
            title: 'Chapter 1',
            body: 'Der Hund schlaeft im Garten.',
            cefrLevel: 'A1',
            config: SharedExerciseConfig(density: 'light'),
          ),
          SharedCollectionItem(
            chapterOrder: 1,
            title: 'Chapter 2',
            sourceUrl: 'https://de.wikisource.org/wiki/Chapter_2',
          ),
        ],
      );

      final json = collection.toJson();
      final decoded = SharedCollectionPayload.fromJson(json);

      expect(decoded.languageCode, 'de');
      expect(decoded.title, 'Short Stories');
      expect(decoded.description, 'A curated set of German texts.');
      expect(decoded.config?.exerciseType, 'articles');
      expect(decoded.config?.paragraphsPerPart, 3);
      expect(decoded.items, hasLength(2));
      expect(decoded.items[0].body, 'Der Hund schlaeft im Garten.');
      expect(decoded.items[0].config?.density, 'light');
      expect(decoded.items[1].body, isNull);
      expect(
        decoded.items[1].sourceUrl,
        'https://de.wikisource.org/wiki/Chapter_2',
      );
    });
  });
}
