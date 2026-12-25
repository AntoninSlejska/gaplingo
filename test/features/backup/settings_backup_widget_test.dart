import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/database/app_database.dart';
import 'package:gaplingo/core/database/database_providers.dart';
import 'package:gaplingo/core/preferences/app_preferences.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/features/backup/data/backup_file_transfer.dart';
import 'package:gaplingo/features/settings/data/app_release_service.dart';
import 'package:gaplingo/features/settings/presentation/settings_screen.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeBackupFileTransfer implements BackupFileTransfer {
  String? lastSavedFileName;
  String? storedJson;

  @override
  Future<String?> saveJsonFile({
    required String fileName,
    required String content,
  }) async {
    lastSavedFileName = fileName;
    storedJson = content;
    return null;
  }

  @override
  Future<String?> pickAndReadJsonFile() async => storedJson;
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testWidgets('SettingsScreen exports and imports JSON backup via confirmation dialog',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
      'preferred_cefr_level': 'b1',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    await db.upsertLanguage(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
    );
    await db.insertUserText(
      languageCode: 'en',
      title: 'Exportable Note',
      body: 'A paragraph saved locally so the SettingsScreen export flow captures it.',
      cefrLevel: 'b1',
      wordCount: 12,
    );

    final fakeTransfer = _FakeBackupFileTransfer();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((ref) async => const {}),
          backupFileTransferProvider.overrideWithValue(fakeTransfer),
          latestReleaseProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Export Backup (.json)'),
      200,
    );
    await tester.tap(find.text('Export Backup (.json)'));
    await tester.pumpAndSettle();

    expect(fakeTransfer.storedJson, isNotNull);
    expect(fakeTransfer.storedJson, contains('Exportable Note'));
    expect(find.text('Backup exported (1 texts, 0 sessions)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Import Backup (.json)'),
      200,
    );
    await tester.tap(find.text('Import Backup (.json)'));
    await tester.pumpAndSettle();

    expect(find.text('Import Backup'), findsOneWidget);
    expect(find.text('Merge'), findsOneWidget);
    expect(find.text('Replace All'), findsOneWidget);

    await tester.tap(find.text('Merge'));
    await tester.pumpAndSettle();

    expect(find.text('Restored 0 texts and 0 sessions'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });

  testWidgets('SettingsScreen opens GitHub repository and issues URLs',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'has_completed_onboarding': true,
      'ui_locale_code': 'en',
      'target_language_code': 'en',
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    final launchedUris = <Uri>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          languagePacksProvider.overrideWith((ref) async => const {}),
          latestReleaseProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: SettingsScreen(
            onLaunchUrl: (uri) async {
              launchedUris.add(uri);
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Source Code (GitHub)'), 200);
    await tester.ensureVisible(find.text('Source Code (GitHub)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Source Code (GitHub)'));
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Report a Problem or Suggest an Improvement'),
      200,
    );
    await tester.ensureVisible(
      find.text('Report a Problem or Suggest an Improvement'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report a Problem or Suggest an Improvement'));
    await tester.pump();

    expect(launchedUris, [
      SettingsScreen.repositoryUri,
      SettingsScreen.issuesUri,
    ]);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
  });
}
