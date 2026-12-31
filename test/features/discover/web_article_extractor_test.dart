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

    test('extracts article from ASP.NET WebForms form-wrapped layout with itemprop articleBody', () {
      const html = '''
      <!DOCTYPE html>
      <html lang="en">
      <head>
        <title>Daily Habits and Health Outcomes</title>
        <meta property="og:title" content="Daily Habits and Health Outcomes">
        <meta property="og:site_name" content="Example Science News">
      </head>
      <body>
        <form id="aspnetForm" method="post" action="/news/sample.aspx">
          <main id="main" class="main-container">
            <div class="in-content-ctas-top"><a href="/download">Download PDF Copy</a></div>
            <div class="content">
              <div id="body-123" class="page-content" itemprop="articleBody">
                <p>Researchers followed a large adult cohort over several years to examine whether routine beverage habits correlated with recorded clinical outcomes.</p>
                <div class="content-sidebar-right"><p>Want to read later? Download your clean PDF copy by clicking here.</p></div>
                <h2>Study design and cohort</h2>
                <p>Participants completed repeated dietary recall questionnaires covering five everyday drinks and water intake across eligible reporting days.</p>
                <div class="related-content-embed related-stories-embed">
                  <h3>Related Stories</h3>
                  <ul>
                    <li><a href="/other-1">Unrelated sleep study headline from sidebar embed</a></li>
                    <li><a href="/other-2">Second unrelated metabolism headline inside article body</a></li>
                  </ul>
                </div>
                <p>Adjusted statistical models showed only modest differences between intake tiers, leaving insufficient evidence to recommend changing habits.</p>
              </div>
            </div>
            <div class="content-citations-wrapper">
              <h2>Citations</h2>
              <p>Please use one of the following formats to cite this article.</p>
            </div>
            <div class="recommended-content">
              <h2>Suggested Reading</h2>
              <p>Recommended diet article headline that should be excluded.</p>
            </div>
            <div id="commentblock">
              <h2>Comments</h2>
              <p>Post a new comment below after signing in.</p>
            </div>
          </main>
          <div class="sidebar-container">
            <article class="article-size-3 interview">
              <p>Sidebar interview teaser card about laboratory instruments and assays that must not replace the main article.</p>
            </article>
          </div>
        </form>
        <div id="suggested-content-slider">
          <div class="sgcnt-content">
            <a href="/suggested">Study highlights an unrelated condition in a floating slider</a>
          </div>
        </div>
      </body>
      </html>
      ''';

      final result = WebArticleExtractor.extractHtml(html, sourceUri: sourceUri);
      expect(result.title, 'Daily Habits and Health Outcomes');
      expect(result.sourceName, 'Example Science News');
      expect(result.body, contains('Researchers followed a large adult cohort'));
      expect(result.body, contains('Study design and cohort'));
      expect(result.body, contains('Participants completed repeated dietary recall'));
      expect(result.body, contains('Adjusted statistical models showed only modest differences'));
      for (final unwanted in const [
        'Study highlights an unrelated condition',
        'Download PDF Copy',
        'Want to read later?',
        'Related Stories',
        'Unrelated sleep study headline',
        'Citations',
        'Please use one of the following formats',
        'Suggested Reading',
        'Recommended diet article headline',
        'Comments',
        'Post a new comment',
        'Sidebar interview teaser card',
      ]) {
        expect(result.body, isNot(contains(unwanted)));
      }
    });

    test('preserves content-wrapping form without semantic landmarks while stripping standalone forms', () {
      const html = '''
      <html lang="en">
      <body>
        <form id="aspnetForm">
          <input type="hidden" name="__VIEWSTATE" value="abc">
          <button type="submit">Submit search</button>
          <div class="content">
            <p>First substantive paragraph inside a plain WebForms container explains how daily reading builds vocabulary depth over time.</p>
            <p>Second substantive paragraph notes that learners retain unfamiliar phrases better when encountering them in coherent stories.</p>
            <p>Third substantive paragraph describes how short practice sessions keep review manageable across busy weekdays.</p>
          </div>
        </form>
      </body>
      </html>
      ''';

      final result = WebArticleExtractor.extractHtml(html, sourceUri: sourceUri);
      expect(result.body, contains('First substantive paragraph inside a plain WebForms container'));
      expect(result.body, contains('Second substantive paragraph notes that learners retain'));
      expect(result.body, contains('Third substantive paragraph describes how short practice'));

      const standaloneFormHtml = '''
      <html lang="en">
      <body>
        <article>
          <p>First article paragraph describing practical reading strategies for learners studying unfamiliar languages each morning.</p>
          <p>Second article paragraph explaining how repeated exposure helps reinforce sentence structure and collocations naturally.</p>
          <form id="newsletter-inline">
            <p>Sign up for our weekly newsletter and receive promotional offers in your inbox every Tuesday morning.</p>
            <input type="email" name="email">
            <button type="submit">Subscribe</button>
          </form>
        </article>
      </body>
      </html>
      ''';

      final standaloneResult = WebArticleExtractor.extractHtml(
        standaloneFormHtml,
        sourceUri: sourceUri,
      );
      expect(standaloneResult.body, contains('First article paragraph describing'));
      expect(standaloneResult.body, contains('Second article paragraph explaining'));
      expect(standaloneResult.body, isNot(contains('Sign up for our weekly newsletter')));
    });

    test('prefers main over lower-scoring outside article card and prefers article inside main', () {
      const outsideCardHtml = '''
      <html lang="en">
      <body>
        <main>
          <p>Main column article paragraph one provides detailed background about acoustic ecology and field recording practices across coastal wetlands.</p>
          <p>Main column article paragraph two compares seasonal migration patterns recorded by autonomous microphones over five consecutive winters.</p>
          <p>Main column article paragraph three explains how conservation teams review spectrogram archives to detect habitat shifts early.</p>
        </main>
        <div class="column-secondary">
          <article>
            <p>Sidebar teaser card summarizing an unrelated product announcement with enough words to pass the forty-word threshold for standalone article selection in older code.</p>
            <p>Additional teaser sentence inside the sidebar card describing upcoming conference dates, registration deadlines, and sponsor booths for attendees.</p>
          </article>
        </div>
      </body>
      </html>
      ''';

      final outsideResult =
          WebArticleExtractor.extractHtml(outsideCardHtml, sourceUri: sourceUri);
      expect(outsideResult.body, contains('Main column article paragraph one'));
      expect(outsideResult.body, contains('Main column article paragraph three'));
      expect(outsideResult.body, isNot(contains('Sidebar teaser card')));

      const nestedArticleHtml = '''
      <html lang="en">
      <body>
        <main>
          <div class="intro-note">
            <p>Utility banner inside main that should be excluded when a nested article holds the real story text and headings.</p>
          </div>
          <article>
            <p>Nested article paragraph one explains how archival maps document shoreline changes along river deltas over more than a century.</p>
            <p>Nested article paragraph two covers digitization workflows that preserve fragile paper folios for public historical research.</p>
            <p>Nested article paragraph three compares early surveyor notes against modern satellite elevation datasets across multiple estuaries.</p>
          </article>
        </main>
      </body>
      </html>
      ''';

      final nestedResult =
          WebArticleExtractor.extractHtml(nestedArticleHtml, sourceUri: sourceUri);
      expect(nestedResult.body, contains('Nested article paragraph one'));
      expect(nestedResult.body, contains('Nested article paragraph three'));
      expect(nestedResult.body, isNot(contains('Utility banner inside main')));

      const promoCardInsideMainHtml = '''
      <html lang="en">
      <body>
        <main>
          <div class="story-body">
            <p>Primary story paragraph one describes how coastal observatories measure tide levels across changing seasonal wind patterns and barometric cycles.</p>
            <p>Primary story paragraph two explains how long-term sensor calibration prevents drift across decades of continuous oceanographic monitoring.</p>
            <p>Primary story paragraph three reviews recent open-data releases that allow independent researchers to compare regional storm surge records.</p>
            <p>Primary story paragraph four summarizes practical lessons for municipal planners maintaining flood protection barriers near river mouths.</p>
            <p>Primary story paragraph five notes that sharing raw station logs alongside processed charts speeds up verification after extreme weather events.</p>
          </div>
          <article class="promo-slot">
            <p>Sponsored webinar announcement inviting readers to register for a live session covering cloud deployment strategies and upcoming product demonstrations next quarter.</p>
            <p>Attendees will receive downloadable checklists, recording links, and brief case studies from partner engineering teams after completing the online registration form.</p>
          </article>
        </main>
      </body>
      </html>
      ''';

      final promoResult = WebArticleExtractor.extractHtml(
        promoCardInsideMainHtml,
        sourceUri: sourceUri,
      );
      expect(promoResult.body, contains('Primary story paragraph one'));
      expect(promoResult.body, contains('Primary story paragraph five'));
    });

    test('strips hidden itemprop articleBody, multi-paragraph comment forms, and password forms', () {
      const hiddenArticleBodyHtml = '''
      <html lang="en">
      <body>
        <div style="display: none;" itemprop="articleBody">
          <p>Hidden fallback article text that must be stripped even when marked with itemprop articleBody inside the document markup.</p>
          <p>Second hidden paragraph ensuring the container would exceed the forty-word minimum if visibility checks were bypassed.</p>
        </div>
        <main>
          <p>Visible main article paragraph one explains practical habits for building reading fluency through short daily practice sessions.</p>
          <p>Visible main article paragraph two notes that checking unknown words in context keeps comprehension steady without slowing momentum.</p>
        </main>
      </body>
      </html>
      ''';

      final hiddenResult = WebArticleExtractor.extractHtml(
        hiddenArticleBodyHtml,
        sourceUri: sourceUri,
      );
      expect(hiddenResult.body, contains('Visible main article paragraph one'));
      expect(hiddenResult.body, isNot(contains('Hidden fallback article text')));

      const commentFormHtml = '''
      <html lang="en">
      <body>
        <article>
          <p>Article paragraph one covers how historians compare parish ledgers against tax rolls to reconstruct rural population trends.</p>
          <p>Article paragraph two shows how cross-referencing independent archives resolves spelling variations in older regional records.</p>
        </article>
        <form class="comment-form">
          <p>Leave a reply below and remember to stay polite and constructive when discussing historical research with other readers.</p>
          <p>Your email address will not be published on the page, and required fields are marked clearly before submission.</p>
          <p>New comments from first-time visitors may be held briefly in a moderation queue before appearing publicly.</p>
          <textarea name="comment"></textarea>
          <button type="submit">Post comment</button>
        </form>
      </body>
      </html>
      ''';

      final commentResult = WebArticleExtractor.extractHtml(
        commentFormHtml,
        sourceUri: sourceUri,
      );
      expect(commentResult.body, contains('Article paragraph one covers'));
      expect(commentResult.body, isNot(contains('Leave a reply below')));

      const loginFormHtml = '''
      <html lang="en">
      <body>
        <form id="login-wall">
          <p>Sign in with your subscriber account to continue reading full investigative reports and archived editions from our newsroom.</p>
          <p>Members receive unrestricted access across mobile and desktop browsers, curated reading lists, and saved research annotations.</p>
          <p>Need help accessing an institutional subscription or resetting credentials? Contact our reader support team anytime.</p>
          <input type="email" name="email">
          <input type="password" name="password">
          <button type="submit">Sign in</button>
        </form>
      </body>
      </html>
      ''';

      expect(
        () => WebArticleExtractor.extractHtml(loginFormHtml, sourceUri: sourceUri),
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
