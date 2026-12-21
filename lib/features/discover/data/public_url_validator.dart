enum UrlImportErrorKind {
  invalidUrl,
  privateNetworkBlocked,
  paywallOrLoginRequired,
  corsBlocked,
  unsupportedContentType,
  responseTooLarge,
  emptyContent,
  networkError,
}

class UrlImportException implements Exception {
  const UrlImportException(this.kind, this.message);

  final UrlImportErrorKind kind;
  final String message;

  @override
  String toString() => 'UrlImportException(${kind.name}): $message';
}

/// Pure-Dart URL and SSRF validator safe for Android, iOS, and Web.
class PublicUrlValidator {
  PublicUrlValidator._();

  static const Set<String> _blockedExactHosts = {
    'localhost',
    'ip6-localhost',
    'ip6-loopback',
    'metadata',
    'metadata.google.internal',
  };

  static const List<String> _blockedSuffixes = [
    '.localhost',
    '.local',
    '.internal',
    '.home.arpa',
    '.lan',
    '.localdomain',
  ];

  static const Set<String> _authOrPaywallSegments = {
    'login',
    'log-in',
    'signin',
    'sign-in',
    'auth',
    'oauth',
    'sso',
    'subscribe',
    'subscription',
    'paywall',
    'account-required',
    'register',
  };

  /// Parses and validates that [rawUrl] is a publicly reachable HTTP(S) URL
  /// without embedded credentials or private/loopback/reserved addresses.
  ///
  /// Throws [FormatException] for syntactically invalid or non-HTTP(S) URLs,
  /// and [UrlImportException] for embedded credentials or blocked hosts.
  static Uri validate(String rawUrl) {
    final trimmed = rawUrl.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw const FormatException('Invalid HTTP(S) URL');
    }

    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') {
      throw const FormatException('Invalid HTTP(S) URL');
    }

    final rawHost = uri.host.trim();
    if (rawHost.isEmpty) {
      throw const FormatException('Invalid HTTP(S) URL');
    }

    if (uri.userInfo.isNotEmpty) {
      throw const UrlImportException(
        UrlImportErrorKind.invalidUrl,
        'URLs with embedded credentials are not allowed.',
      );
    }

    final normalizedHost = _normalizeHost(rawHost);
    if (_isBlockedHost(normalizedHost)) {
      throw UrlImportException(
        UrlImportErrorKind.privateNetworkBlocked,
        'Blocked private or local network host: $normalizedHost',
      );
    }

    return uri;
  }

  /// Returns true when a redirect lands on an auth or paywall route that was
  /// not present in [original].
  static bool isLikelyAuthOrPaywallRedirect(Uri original, Uri finalUri) {
    if (original.path == finalUri.path && original.host == finalUri.host) {
      return false;
    }

    final originalSegments = original.pathSegments
        .map((s) => s.toLowerCase().trim())
        .where((s) => s.isNotEmpty)
        .toSet();

    for (final segment in finalUri.pathSegments) {
      final lower = segment.toLowerCase().trim();
      if (_authOrPaywallSegments.contains(lower) &&
          !originalSegments.contains(lower)) {
        return true;
      }
    }
    return false;
  }

  static String _normalizeHost(String rawHost) {
    var host = rawHost.trim().toLowerCase();
    if (host.startsWith('[') && host.endsWith(']') && host.length > 2) {
      host = host.substring(1, host.length - 1);
    }
    while (host.endsWith('.') && host.length > 1) {
      host = host.substring(0, host.length - 1);
    }
    return host;
  }

  static bool _isBlockedHost(String host) {
    if (host.isEmpty) return true;
    if (_blockedExactHosts.contains(host)) return true;

    for (final suffix in _blockedSuffixes) {
      if (host.endsWith(suffix)) return true;
    }

    // IPv6 literal (contains colon).
    if (host.contains(':')) {
      final bytes = _parseIpv6(host);
      if (bytes == null) return true;
      return _isBlockedIpv6(bytes);
    }

    // IPv4 literal, including decimal/hex/octal obfuscated notations.
    final ipv4Bytes = _parseIpv4(host);
    if (ipv4Bytes != null) {
      return _isBlockedIpv4(ipv4Bytes);
    }

    // Block single-label intranet hostnames without a dot.
    if (!host.contains('.')) {
      return true;
    }

    return false;
  }

  static bool _isBlockedIpv4(List<int> b) {
    final a = b[0];
    final c = b[1];
    final d = b[2];

    if (a == 0) return true; // 0.0.0.0/8 (unspecified / "this host")
    if (a == 10) return true; // 10.0.0.0/8 (RFC 1918)
    if (a == 100 && c >= 64 && c <= 127) return true; // 100.64.0.0/10 (CGNAT)
    if (a == 127) return true; // 127.0.0.0/8 (loopback)
    if (a == 169 && c == 254) return true; // 169.254.0.0/16 (link-local/metadata)
    if (a == 172 && c >= 16 && c <= 31) return true; // 172.16.0.0/12 (RFC 1918)
    if (a == 192 && c == 0 && d == 0) return true; // 192.0.0.0/24 (IETF protocol)
    if (a == 192 && c == 0 && d == 2) return true; // 192.0.2.0/24 (TEST-NET-1)
    if (a == 192 && c == 168) return true; // 192.168.0.0/16 (RFC 1918)
    if (a == 198 && (c == 18 || c == 19)) return true; // 198.18.0.0/15 (benchmark)
    if (a == 198 && c == 51 && d == 100) return true; // 198.51.100.0/24 (TEST-NET-2)
    if (a == 203 && c == 0 && d == 113) return true; // 203.0.113.0/24 (TEST-NET-3)
    if (a >= 224) return true; // 224.0.0.0/4 multicast & 240.0.0.0/4 reserved
    return false;
  }

  static bool _isBlockedIpv6(List<int> b) {
    final allZero = b.every((byte) => byte == 0);
    if (allZero) return true; // ::

    final isLoopback =
        b.sublist(0, 15).every((byte) => byte == 0) && b[15] == 1;
    if (isLoopback) return true; // ::1

    if ((b[0] & 0xfe) == 0xfc) return true; // fc00::/7 (unique local)
    if (b[0] == 0xfe && (b[1] & 0xc0) == 0x80) return true; // fe80::/10 (link-local)
    if (b[0] == 0xff) return true; // ff00::/8 (multicast)

    // 2001:db8::/32 (documentation)
    if (b[0] == 0x20 && b[1] == 0x01 && b[2] == 0x0d && b[3] == 0xb8) {
      return true;
    }

    // ::ffff:0:0/96 (IPv4-mapped IPv6)
    final isV4Mapped = b.sublist(0, 10).every((byte) => byte == 0) &&
        b[10] == 0xff &&
        b[11] == 0xff;
    if (isV4Mapped) {
      return _isBlockedIpv4(b.sublist(12, 16));
    }

    // ::/96 (deprecated IPv4-compatible IPv6)
    final isV4Compat = b.sublist(0, 12).every((byte) => byte == 0);
    if (isV4Compat) {
      return _isBlockedIpv4(b.sublist(12, 16));
    }

    // 64:ff9b::/96 (NAT64 well-known prefix)
    final isNat64 = b[0] == 0x00 &&
        b[1] == 0x64 &&
        b[2] == 0xff &&
        b[3] == 0x9b &&
        b.sublist(4, 12).every((byte) => byte == 0);
    if (isNat64) {
      return _isBlockedIpv4(b.sublist(12, 16));
    }

    return false;
  }

  /// Parses standard dotted-quad as well as 1/2/3-part, octal, and hex IPv4
  /// forms accepted by legacy URL resolvers.
  static List<int>? _parseIpv4(String host) {
    final parts = host.split('.');
    if (parts.isEmpty || parts.length > 4) return null;

    final values = <int>[];
    for (final part in parts) {
      final parsed = _parseIpv4Part(part);
      if (parsed == null) return null;
      values.add(parsed);
    }

    // Validate component bounds per POSIX inet_aton rules.
    for (var i = 0; i < values.length - 1; i++) {
      if (values[i] < 0 || values[i] > 255) return null;
    }

    final last = values.last;
    switch (values.length) {
      case 1:
        if (last < 0 || last > 0xFFFFFFFF) return null;
        return [
          (last >> 24) & 0xff,
          (last >> 16) & 0xff,
          (last >> 8) & 0xff,
          last & 0xff,
        ];
      case 2:
        if (last < 0 || last > 0xFFFFFF) return null;
        return [
          values[0],
          (last >> 16) & 0xff,
          (last >> 8) & 0xff,
          last & 0xff,
        ];
      case 3:
        if (last < 0 || last > 0xFFFF) return null;
        return [
          values[0],
          values[1],
          (last >> 8) & 0xff,
          last & 0xff,
        ];
      case 4:
        if (last < 0 || last > 255) return null;
        return values;
      default:
        return null;
    }
  }

  static final RegExp _hexPartRegex = RegExp(r'^0x[0-9a-f]+$');
  static final RegExp _octalPartRegex = RegExp(r'^0[0-7]+$');
  static final RegExp _decimalPartRegex = RegExp(r'^[0-9]+$');

  static int? _parseIpv4Part(String part) {
    if (part.isEmpty) return null;
    if (_hexPartRegex.hasMatch(part)) {
      return int.tryParse(part.substring(2), radix: 16);
    }
    if (_octalPartRegex.hasMatch(part)) {
      return int.tryParse(part.substring(1), radix: 8);
    }
    if (_decimalPartRegex.hasMatch(part)) {
      return int.tryParse(part, radix: 10);
    }
    return null;
  }

  static List<int>? _parseIpv6(String rawHost) {
    // Strip optional zone ID (e.g., fe80::1%eth0).
    final zoneIdx = rawHost.indexOf('%');
    final host = zoneIdx >= 0 ? rawHost.substring(0, zoneIdx) : rawHost;

    final doubleColonParts = host.split('::');
    if (doubleColonParts.length > 2) return null;

    List<int>? parseGroups(String segment, {required bool allowEmbeddedV4}) {
      if (segment.isEmpty) return [];
      final rawGroups = segment.split(':');
      final groups = <int>[];
      for (var i = 0; i < rawGroups.length; i++) {
        final g = rawGroups[i];
        if (allowEmbeddedV4 && i == rawGroups.length - 1 && g.contains('.')) {
          final v4 = _parseIpv4(g);
          if (v4 == null) return null;
          groups.add((v4[0] << 8) | v4[1]);
          groups.add((v4[2] << 8) | v4[3]);
          continue;
        }
        if (g.isEmpty || g.length > 4) return null;
        final val = int.tryParse(g, radix: 16);
        if (val == null || val < 0 || val > 0xffff) return null;
        groups.add(val);
      }
      return groups;
    }

    List<int> groups;
    if (doubleColonParts.length == 2) {
      final head = parseGroups(doubleColonParts[0], allowEmbeddedV4: false);
      final tail = parseGroups(doubleColonParts[1], allowEmbeddedV4: true);
      if (head == null || tail == null) return null;
      final missing = 8 - head.length - tail.length;
      if (missing < 1) return null;
      groups = [...head, ...List.filled(missing, 0), ...tail];
    } else {
      final parsed = parseGroups(host, allowEmbeddedV4: true);
      if (parsed == null || parsed.length != 8) return null;
      groups = parsed;
    }

    final bytes = <int>[];
    for (final group in groups) {
      bytes.add((group >> 8) & 0xff);
      bytes.add(group & 0xff);
    }
    return bytes;
  }
}
