import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/language_pack.dart';
import '../domain/text_source_adapter.dart';
import 'global_voices_source_adapter.dart';
import 'mediawiki_source_adapter.dart';

class SourceAdapterRegistry {
  static TextSourceAdapter? buildAdapter({
    required LanguageSourceConfig config,
    required String languageCode,
    required Dio dio,
  }) {
    return switch (config.adapterType) {
      'mediawiki' => MediaWikiSourceAdapter(
          config: config,
          languageCode: languageCode,
          dio: dio,
        ),
      'wordpress' => GlobalVoicesSourceAdapter(
          config: config,
          languageCode: languageCode,
          dio: dio,
        ),
      _ => null,
    };
  }
}

final sourceAdaptersForActiveLanguageProvider =
    Provider<List<TextSourceAdapter>>((ref) {
  final lang = ref.watch(
    appPreferencesProvider.select((s) => s.targetLanguageCode),
  );
  final packs = ref.watch(languagePacksProvider).valueOrNull;
  final pack = packs?[lang];
  if (pack == null) return const [];

  final dio = ref.watch(dioProvider);
  final adapters = <TextSourceAdapter>[];
  for (final source in pack.sources) {
    final adapter = SourceAdapterRegistry.buildAdapter(
      config: source,
      languageCode: lang,
      dio: dio,
    );
    if (adapter != null) {
      adapters.add(adapter);
    }
  }
  return adapters;
});
