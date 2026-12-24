import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/features/discover/data/public_url_validator.dart';
import 'package:gaplingo/features/discover/data/web_article_extractor.dart';

void main() {
  final sourceUri = Uri.parse('https://blog.example.org/posts/morning-coffee');

  group('WebArticleExtractor.extractHtml', () {
    test('extracts article prose and metadata while stripping boilerplate', () {
      const html = '''
      <!DOCTYPE html>
      <html lang="en-US">
      <head>
        <title>Morning Coffee Rituals | Example Blog</title>
        <meta property="og:title" content="Morning Coffee Rituals | Example Blog">
        <meta property="og:site_name" content="Example Blog">
        <meta name="author" content="Ada Lovelace">
      </head>
      <body>
        <nav><a href="/">Home</a><a href="/about">About</a></nav>
        <div class="cookie-banner">Accept all cookies right now.</div>
        <article>
          <h1>Morning Coffee Rituals</h1>
          <p>Brewing coffee slowly in the morning gives learners a calm moment to focus on new vocabulary before the day begins.</p>
          <p>Reading short public essays while sipping a warm cup helps reinforce grammar patterns naturally across repeated sessions.</p>
          <aside class="sidebar"><p>Subscribe to our newsletter for ads.</p></aside>
        </article>
        <footer><p>Copyright Example Blog</p></footer>
        <script>window.__secret = "ignore";</script>
      </body>
      </html>
      ''';

      final result = WebArticleExtractor.extractHtml(html, sourceUri: sourceUri);
      expect(result.title, 'Morning Coffee Rituals');
      expect(result.sourceName, 'Example Blog');
      expect(result.author, 'Ada Lovelace');
      expect(result.languageHint, 'en');
      expect(result.body, contains('Brewing coffee slowly'));
      expect(result.body, contains('reinforce grammar patterns'));
      expect(result.body, isNot(contains('Accept all cookies')));
      expect(result.body, isNot(contains('Copyright Example Blog')));
      expect(result.body, isNot(contains('window.__secret')));
      expect(result.body, isNot(contains('Subscribe to our newsletter')));
    });

    test('rejects JSON-LD paywalled article', () {
      const html = '''
      <html>
      <head>
        <title>Locked Story</title>
        <script type="application/ld+json">
          {"@type": "NewsArticle", "headline": "Locked Story", "isAccessibleForFree": false}
        </script>
      </head>
      <body>
        <article><p>This teaser paragraph is only a preview of a paid subscriber article for testing paywall detection.</p></article>
      </body>
      </html>
      ''';

      expect(
        () => WebArticleExtractor.extractHtml(html, sourceUri: sourceUri),
        throwsA(
          isA<UrlImportException>().having(
            (e) => e.kind,
            'kind',
            UrlImportErrorKind.paywallOrLoginRequired,
          ),
        ),
      );
    });

    test('rejects locked article:content_tier meta tag', () {
      const html = '''
      <html>
      <head>
        <meta property="article:content_tier" content="locked">
      </head>
      <body>
        <article><p>Subscribers only content preview that should not be imported automatically by the application.</p></article>
      </body>
      </html>
      ''';

      expect(
        () => WebArticleExtractor.extractHtml(html, sourceUri: sourceUri),
        throwsA(
          isA<UrlImportException>().having(
            (e) => e.kind,
            'kind',
            UrlImportErrorKind.paywallOrLoginRequired,
          ),
        ),
      );
    });

    test('rejects login wall page containing password input and short text', () {
      const html = '''
      <html>
      <head><title>Sign in</title></head>
      <body>
        <h1>Sign in to continue reading</h1>
        <form><input type="email"><input type="password"></form>
      </body>
      </html>
      ''';

      expect(
        () => WebArticleExtractor.extractHtml(html, sourceUri: sourceUri),
        throwsA(
          isA<UrlImportException>().having(
            (e) => e.kind,
            'kind',
            UrlImportErrorKind.paywallOrLoginRequired,
          ),
        ),
      );
    });

    test('strips heavy script, style, and svg blocks while keeping JSON-LD', () {
      final hugeScript = 'var x = "${'a' * 5000}";';
      final hugeStyle = '.cls { color: red; } /* ${'b' * 5000} */';
      final hugeSvg = '<svg viewBox="0 0 100 100">${'<path d="M0 0"/>' * 200}</svg>';
      final html = '''
      <html lang="en">
        <head>
          <style>$hugeStyle</style>
          <script>$hugeScript</script>
          <script type="application/ld+json">
            {"@type":"NewsArticle","headline":"Voyager 1 Resumes Science Data","author":{"name":"Ashley Strickland"}}
          </script>
        </head>
        <body>
          $hugeSvg
          <article>
            <p>NASA spacecraft Voyager 1 resumed returning science data from interstellar space after a brief communication pause.</p>
            <p>Engineers adjusted the flight data subsystem and verified clean telemetry across all active instruments.</p>
          </article>
        </body>
      </html>
      ''';

      final extracted = WebArticleExtractor.extractHtml(
        html,
        sourceUri: Uri.parse('https://edition.cnn.com/2026/12/23/science/voyager-1'),
      );
      expect(extracted.title, 'Voyager 1 Resumes Science Data');
      expect(extracted.author, 'Ashley Strickland');
      expect(extracted.body, contains('Voyager 1 resumed returning science data'));
      expect(extracted.body, isNot(contains('var x =')));

      final paywalledHtml = '''
      <html lang="en">
        <head>
          <script>$hugeScript</script>
          <script type="application/ld+json">
            {"@type":"NewsArticle","isAccessibleForFree":false}
          </script>
        </head>
        <body><article><p>Preview paragraph that appears before a subscription gate blocks the rest of the article.</p></article></body>
      </html>
      ''';

      expect(
        () => WebArticleExtractor.extractHtml(
          paywalledHtml,
          sourceUri: sourceUri,
        ),
        throwsA(
          isA<UrlImportException>().having(
            (e) => e.kind,
            'kind',
            UrlImportErrorKind.paywallOrLoginRequired,
          ),
        ),
      );
    });

    test('throws emptyContent when page has insufficient prose', () {
      const html = '<html><body><p>Too short</p></body></html>';
      expect(
        () => WebArticleExtractor.extractHtml(html, sourceUri: sourceUri),
        throwsA(
          isA<UrlImportException>().having(
            (e) => e.kind,
            'kind',
            UrlImportErrorKind.emptyContent,
          ),
        ),
      );
    });
  });

  group('WebArticleExtractor.extractPlainText', () {
    test('normalizes plain text paragraphs and derives title', () {
      const text =
          'A Short Essay\r\n\r\nReading plain text documents from public archives is a reliable way to study language patterns.';
      final result = WebArticleExtractor.extractPlainText(
        text,
        sourceUri: Uri.parse('https://www.example.org/files/essay.txt'),
      );
      expect(result.title, 'A Short Essay');
      expect(result.sourceName, 'example.org');
      expect(result.body, contains('Reading plain text documents'));
    });
  });
}
