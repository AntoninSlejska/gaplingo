import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/core/theme/app_theme.dart';
import 'package:gaplingo/core/widgets/source_attribution_footer.dart';
import 'package:gaplingo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.dark(),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

void main() {
  testWidgets('wraps attribution text in a SelectionArea', (tester) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const SourceAttributionFooter(
          sourceName: 'Wikisource (EN)',
          license: 'Public Domain / CC BY-SA',
          sourceUrl: 'https://en.wikisource.org/wiki/Papuan_Fairy_Tales',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final selectionArea = find.byType(SelectionArea);
    expect(selectionArea, findsOneWidget);
    expect(
      find.descendant(
        of: selectionArea,
        matching: find.text(
          'Source: Wikisource (EN) (Public Domain / CC BY-SA)',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping https link launches URL and copy writes clipboard',
      (tester) async {
    Uri? launchedUri;
    String? copiedText;

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    const url = 'https://en.wikisource.org/wiki/Papuan_Fairy_Tales';
    await tester.pumpWidget(
      _wrapWithApp(
        SourceAttributionFooter(
          sourceName: 'Wikisource (EN)',
          license: 'Public Domain / CC BY-SA',
          sourceUrl: url,
          onLaunchUrl: (uri) async {
            launchedUri = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(url));
    await tester.pump();
    expect(launchedUri, Uri.parse(url));

    await tester.tap(find.byIcon(Icons.copy_rounded));
    await tester.pump();
    expect(copiedText, url);
    expect(find.text('Source link copied to clipboard'), findsOneWidget);
  });

  testWidgets('hides link and copy controls for internal gaplingo:// URLs',
      (tester) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const SourceAttributionFooter(
          sourceName: 'GapLingo Starter',
          license: 'CC0',
          sourceUrl: 'gaplingo://starter/en/test',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SelectionArea), findsOneWidget);
    expect(find.text('Source: GapLingo Starter (CC0)'), findsOneWidget);
    expect(find.text('gaplingo://starter/en/test'), findsNothing);
    expect(find.byIcon(Icons.open_in_new_rounded), findsNothing);
    expect(find.byIcon(Icons.copy_rounded), findsNothing);
  });

  testWidgets('compact mode displays source title and clickable URL',
      (tester) async {
    Uri? launchedUri;
    const url = 'https://example.org/story';

    await tester.pumpWidget(
      _wrapWithApp(
        SourceAttributionFooter(
          compact: true,
          sourceTitle: 'Sample Story',
          sourceName: 'Example Org',
          license: 'Personal Study (Imported URL)',
          sourceUrl: url,
          onLaunchUrl: (uri) async {
            launchedUri = uri;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sample Story · Example Org'), findsOneWidget);
    await tester.tap(find.text(url));
    await tester.pump();
    expect(launchedUri, Uri.parse(url));
  });
}
