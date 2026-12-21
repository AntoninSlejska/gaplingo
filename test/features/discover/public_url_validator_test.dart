import 'package:flutter_test/flutter_test.dart';
import 'package:gaplingo/features/discover/data/public_url_validator.dart';

void main() {
  group('PublicUrlValidator.validate', () {
    test('accepts standard public HTTP and HTTPS URLs', () {
      expect(
        PublicUrlValidator.validate('https://example.org/articles/sample').host,
        'example.org',
      );
      expect(
        PublicUrlValidator.validate('http://news.example.co.uk/story?id=42')
            .scheme,
        'http',
      );
    });

    test('throws FormatException for invalid syntax or non-HTTP(S) schemes', () {
      for (final raw in [
        '',
        'not-a-url',
        'file:///etc/passwd',
        'javascript:alert(1)',
        'ftp://example.org/file.txt',
        'data:text/html,<h1>Hi</h1>',
      ]) {
        expect(
          () => PublicUrlValidator.validate(raw),
          throwsFormatException,
          reason: 'Expected FormatException for $raw',
        );
      }
    });

    test('rejects URLs with embedded credentials', () {
      expect(
        () => PublicUrlValidator.validate('https://user:pass@example.org/page'),
        throwsA(
          isA<UrlImportException>().having(
            (e) => e.kind,
            'kind',
            UrlImportErrorKind.invalidUrl,
          ),
        ),
      );
    });

    test('blocks localhost, local domains, single-label hosts, and private IPs',
        () {
      const blockedUrls = [
        'http://localhost/admin',
        'http://sub.localhost/test',
        'http://printer.local/status',
        'http://service.internal/metrics',
        'http://router.home.arpa/',
        'http://intranet/docs',
        'http://127.0.0.1/',
        'http://127.0.1.5:8080/page',
        'http://0.0.0.0/',
        'http://10.0.0.1/secret',
        'http://172.16.0.1/',
        'http://192.168.1.1/',
        'http://169.254.169.254/latest/meta-data/',
        'http://100.64.0.1/',
        'http://224.0.0.1/',
        'http://2130706433/', // decimal 127.0.0.1
        'http://0x7f000001/', // hex 127.0.0.1
        'http://0177.0.0.1/', // octal 127.0.0.1
        'http://[::1]/',
        'http://[::]/',
        'http://[fc00::1]/',
        'http://[fd12:3456::1]/',
        'http://[fe80::1]/',
        'http://[::ffff:127.0.0.1]/',
        'http://[::ffff:192.168.0.1]/',
        'http://metadata.google.internal/computeMetadata/v1/',
      ];

      for (final raw in blockedUrls) {
        expect(
          () => PublicUrlValidator.validate(raw),
          throwsA(
            isA<UrlImportException>().having(
              (e) => e.kind,
              'kind',
              UrlImportErrorKind.privateNetworkBlocked,
            ),
          ),
          reason: 'Expected privateNetworkBlocked for $raw',
        );
      }
    });

    test('allows public IPv4 and IPv6 literals', () {
      expect(PublicUrlValidator.validate('https://93.184.216.34/').host,
          '93.184.216.34');
      expect(
        PublicUrlValidator.validate('https://[2606:2800:220:1:248:1893:25c8:1946]/')
            .scheme,
        'https',
      );
    });
  });

  group('PublicUrlValidator.isLikelyAuthOrPaywallRedirect', () {
    test('detects redirect to login or subscribe path', () {
      expect(
        PublicUrlValidator.isLikelyAuthOrPaywallRedirect(
          Uri.parse('https://example.org/article/123'),
          Uri.parse('https://example.org/login?next=/article/123'),
        ),
        isTrue,
      );
      expect(
        PublicUrlValidator.isLikelyAuthOrPaywallRedirect(
          Uri.parse('https://example.org/news/story'),
          Uri.parse('https://example.org/subscribe'),
        ),
        isTrue,
      );
    });

    test('ignores normal redirects and URLs already containing segment', () {
      expect(
        PublicUrlValidator.isLikelyAuthOrPaywallRedirect(
          Uri.parse('https://example.org/article/123'),
          Uri.parse('https://www.example.org/articles/123-clean-slug'),
        ),
        isFalse,
      );
      expect(
        PublicUrlValidator.isLikelyAuthOrPaywallRedirect(
          Uri.parse('https://example.org/login/help'),
          Uri.parse('https://example.org/login/help-faq'),
        ),
        isFalse,
      );
    });
  });
}
