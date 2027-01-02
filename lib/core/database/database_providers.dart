import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/language_pack.dart';
import '../preferences/app_preferences.dart';
import 'app_database.dart';
import 'database_seeder.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final languagePacksProvider = FutureProvider<Map<String, LanguagePack>>((ref) {
  return DatabaseSeeder.loadLanguagePacks();
});

final databaseSeedProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  await DatabaseSeeder.seedIfNeeded(
    db,
    excludedStarterKeys:
        AppPreferencesNotifier.readDeletedStarterTextKeys(prefs),
  );
});
