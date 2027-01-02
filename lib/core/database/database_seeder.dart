import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../../domain/models/language_pack.dart';
import '../../domain/nlp/unicode_tokenizer.dart';
import 'app_database.dart';

class DatabaseSeeder {
  static const supportedPackPaths = [
    'assets/language_packs/en.json',
    'assets/language_packs/fr.json',
    'assets/language_packs/de.json',
    'assets/language_packs/cs.json',
  ];

  static const starterCorpusPaths = {
    'en': 'assets/starter_corpus/en_starter.json',
    'fr': 'assets/starter_corpus/fr_starter.json',
    'de': 'assets/starter_corpus/de_starter.json',
    'cs': 'assets/starter_corpus/cs_starter.json',
  };

  static Future<Map<String, LanguagePack>> loadLanguagePacks([
    AssetBundle? bundle,
  ]) async {
    final assetBundle = bundle ?? rootBundle;
    final packs = <String, LanguagePack>{};
    for (final path in supportedPackPaths) {
      final raw = await assetBundle.loadString(path);
      final pack = LanguagePack.fromJsonString(raw);
      packs[pack.code] = pack;
    }
    return packs;
  }

  static String starterTextKey(String languageCode, String sourceUrl) {
    final lang = languageCode.trim().toLowerCase();
    final url = sourceUrl.trim();
    if (lang.isEmpty || url.isEmpty) return '';
    return '$lang|$url';
  }

  static Future<void> seedIfNeeded(
    AppDatabase db, {
    AssetBundle? bundle,
    Set<String> excludedStarterKeys = const {},
  }) async {
    final assetBundle = bundle ?? rootBundle;
    final packs = await loadLanguagePacks(assetBundle);

    for (final pack in packs.values) {
      await db.upsertLanguage(
        code: pack.code,
        nativeName: pack.nativeName,
        englishName: pack.englishName,
      );
    }

    for (final entry in starterCorpusPaths.entries) {
      final langCode = entry.key;
      final raw = await assetBundle.loadString(entry.value);
      final list = jsonDecode(raw) as List<dynamic>;
      final companions = <TextsCompanion>[];
      for (final item in list) {
        final map = item as Map<String, dynamic>;
        final sourceUrl = map['sourceUrl'] as String?;
        if (sourceUrl != null &&
            excludedStarterKeys.contains(starterTextKey(langCode, sourceUrl))) {
          continue;
        }
        final body = map['body'] as String;
        companions.add(
          TextsCompanion.insert(
            languageCode: langCode,
            title: map['title'] as String,
            body: body,
            cefrLevel: (map['cefrLevel'] as String).toLowerCase(),
            wordCount: UnicodeTokenizer.countWords(body),
            sourceType: map['sourceType'] as String? ?? 'bundled',
            sourceName: map['sourceName'] as String? ?? 'GapLingo Starter',
            sourceUrl: Value(sourceUrl),
            author: Value(map['author'] as String?),
            license: map['license'] as String? ?? 'Public Domain',
          ),
        );
      }
      await db.upsertSeedTexts(companions);
    }
  }
}
