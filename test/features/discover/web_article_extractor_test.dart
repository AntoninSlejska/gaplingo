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

    test('strips TechRadar-style share dropdown, author bio, and popular widgets', () {
      const html = '''
      <!DOCTYPE html>
      <html lang="en">
      <head>
        <title>New LLM uses 96% less energy | TechRadar</title>
        <meta property="og:site_name" content="TechRadar">
      </head>
      <body>
        <article>
          <div id="article-body" class="text-copy bodyCopy auto">
            <div id="utility-bar" class="flex justify-between">
              <div data-component-name="Social:Dropdown" role="menu" id="utilitybar__dropdown--share">
                <ul>
                  <li><button type="button" data-platform="copy_link" role="menuitem">Copy link</button></li>
                  <li><a href="https://www.facebook.com/sharer/sharer.php?u=https://example.org/p" data-platform="facebook" aria-label="Share this page on Facebook" role="menuitem">Facebook</a></li>
                  <li><a href="https://twitter.com/intent/tweet?url=https://example.org/p" data-platform="X" aria-label="Share this page on X" role="menuitem">X</a></li>
                  <li><a href="whatsapp://send?text=https://example.org/p" data-platform="whatsapp" aria-label="Share this page on WhatsApp" role="menuitem">Whatsapp</a></li>
                  <li><a href="https://www.reddit.com/submit?url=https://example.org/p" data-platform="reddit" aria-label="Share this page on Reddit" role="menuitem">Reddit</a></li>
                  <li><a href="https://www.pinterest.com/pin/create/button/?url=https://example.org/p" data-platform="pinterest" aria-label="Share this page on Pinterest" role="menuitem">Pinterest</a></li>
                  <li><a href="https://share.flipboard.com/bookmarklet/popout?v=2" data-platform="flipboard" aria-label="Share this page on Flipboard" role="menuitem">Flipboard</a></li>
                  <li><a href="https://www.threads.net/intent/post?url=https://example.org/p" data-platform="threads" aria-label="Share this page on Threads" role="menuitem">Threads</a></li>
                  <li><a href="mailto:?subject=Article&amp;body=https://example.org/p" data-platform="email" aria-label="Share this page on your Email" role="menuitem">Email</a></li>
                  <li><a href="https://www.instagram.com/techradar/" data-platform="instagram" role="menuitem">Instagram</a></li>
                </ul>
              </div>
            </div>
            <ul>
              <li>Researchers develop a language model that uses over 96% less energy</li>
              <li>Removes calculations responsible for substantial processing demands</li>
            </ul>
            <p>Engineers developed an alternative architecture that avoids costly matrix multiplications during inference.</p>
            <p>The prototype achieved comparable benchmark accuracy while running on specialized low-power hardware.</p>
          </div>
          <div id="slice-container-authorBio" class="slice-author-bio">
            <p>Efosa has been writing about technology for over 7 years.</p>
          </div>
          <section class="popular-box">
            <ol>
              <li><a href="/other-story">Popular article headline that should be excluded</a></li>
            </ol>
          </section>
        </article>
      </body>
      </html>
      ''';

      final result = WebArticleExtractor.extractHtml(html, sourceUri: sourceUri);
      expect(
        result.body,
        startsWith('Researchers develop a language model that uses over 96% less energy'),
      );
      expect(
        result.body,
        contains('Removes calculations responsible for substantial processing demands'),
      );
      expect(
        result.body,
        contains('Engineers developed an alternative architecture'),
      );
      expect(
        result.body,
        contains('comparable benchmark accuracy'),
      );
      for (final unwanted in const [
        'Facebook',
        'Whatsapp',
        'Reddit',
        'Pinterest',
        'Flipboard',
        'Threads',
        'Email',
        'Instagram',
        'Copy link',
        'Efosa has been writing about technology',
        'Popular article headline',
      ]) {
        expect(result.body, isNot(contains(unwanted)));
      }
    });

    test('strips unstyled link-only social share list without roles or share classes', () {
      const html = '''
      <html lang="en">
      <body>
        <article>
          <div class="flex gap-2">
            <ul>
              <li><button type="button">Copy link</button></li>
              <li><a href="https://www.facebook.com/sharer/sharer.php?u=https://example.org/p">Facebook</a></li>
              <li><a href="https://twitter.com/intent/tweet?url=https://example.org/p">X</a></li>
              <li><a href="https://www.instagram.com/example/">Instagram</a></li>
              <li><a href="mailto:?subject=Article">Email</a></li>
            </ul>
          </div>
          <p>Main prose paragraph discussing how language models process tokens efficiently on edge devices.</p>
          <p>Second paragraph describing benchmark evaluations across standard reasoning tasks.</p>
        </article>
      </body>
      </html>
      ''';

      final result = WebArticleExtractor.extractHtml(html, sourceUri: sourceUri);
      expect(
        result.body,
        startsWith('Main prose paragraph discussing how language models'),
      );
      expect(result.body, contains('Second paragraph describing benchmark evaluations'));
      for (final unwanted in const [
        'Copy link',
        'Facebook',
        'Instagram',
        'Email',
      ]) {
        expect(result.body, isNot(contains(unwanted)));
      }
    });

    test('strips inline display:none elements and ARIA widget roles', () {
      const html = '''
      <html lang="en">
      <body>
        <article>
          <div style="display: none;">Hidden tracking notice that should not appear in imported text.</div>
          <div role="toolbar"><a href="/print">Print</a><a href="/save">Save</a></div>
          <div role="dialog"><p>Subscribe to unlock bonus newsletter digests right now.</p></div>
          <div role="complementary"><p>Sponsored links and unrelated sidebar recommendations.</p></div>
          <p>Primary article text explains practical ways to practice vocabulary in daily reading sessions.</p>
          <p>Short public articles provide natural context for grammar structures and idioms.</p>
        </article>
      </body>
      </html>
      ''';

      final result = WebArticleExtractor.extractHtml(html, sourceUri: sourceUri);
      expect(result.body, contains('Primary article text explains practical ways'));
      expect(result.body, contains('natural context for grammar structures'));
      expect(result.body, isNot(contains('Hidden tracking notice')));
      expect(result.body, isNot(contains('Print')));
      expect(result.body, isNot(contains('Subscribe to unlock bonus')));
      expect(result.body, isNot(contains('Sponsored links')));
    });

    test('preserves legitimate market-share, social-impact, and encyclopedic platform link sections', () {
      const html = '''
      <html lang="en">
      <body>
        <article>
          <section id="market-share">
            <p>Market share grew across regional hardware vendors during the second quarter.</p>
          </section>
          <div id="social-impact">
            <p>Social impact studies examine how edge devices lower electricity demand.</p>
          </div>
          <ul>
            <li><a href="https://en.wikipedia.org/wiki/Instagram">Instagram</a></li>
            <li><a href="https://en.wikipedia.org/wiki/Reddit">Reddit</a></li>
            <li><a href="https://en.wikipedia.org/wiki/Threads_(social_network)">Threads</a></li>
          </ul>
          <p>Understanding these platforms in historical context helps readers interpret modern media coverage.</p>
        </article>
      </body>
      </html>
      ''';

      final result = WebArticleExtractor.extractHtml(html, sourceUri: sourceUri);
      expect(result.body, contains('Market share grew across regional hardware vendors'));
      expect(result.body, contains('Social impact studies examine how edge devices'));
      expect(result.body, contains('Instagram'));
      expect(result.body, contains('Reddit'));
      expect(result.body, contains('Threads'));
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
