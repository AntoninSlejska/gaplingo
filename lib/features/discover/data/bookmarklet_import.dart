import 'dart:convert';

import '../../share/domain/share_payload.dart';
import 'public_url_validator.dart';

class BookmarkletPayload {
  const BookmarkletPayload({
    required this.title,
    required this.body,
    required this.sourceUrl,
    this.sourceName,
    this.languageCode,
  });

  final String title;
  final String body;
  final String sourceUrl;
  final String? sourceName;
  final String? languageCode;
}

/// Encodes, decodes, and generates the client-side Bookmarklet used to pass
/// public page text strictly via URL hash fragment (`#/import-text?b=...`).
class BookmarkletImport {
  BookmarkletImport._();

  static const int maxEncodedChars = 65536;
  static const int maxDecodedBytes = 128 * 1024;
  static const int maxScriptBodyChars = 20000;
  static const int _maxEncodedScriptChars = 65536;

  static final RegExp _urlInTextRegex = RegExp(
    r'https?://[^\s<>"{}|\\^`\[\]]+',
    caseSensitive: false,
  );

  static String encodePayload(BookmarkletPayload payload) {
    final map = <String, dynamic>{
      't': payload.title.trim(),
      'b': payload.body.trim(),
      'u': payload.sourceUrl.trim(),
      if (payload.sourceName != null && payload.sourceName!.trim().isNotEmpty)
        's': payload.sourceName!.trim(),
      if (payload.languageCode != null && payload.languageCode!.trim().isNotEmpty)
        'l': payload.languageCode!.trim().toLowerCase(),
    };
    final bytes = utf8.encode(jsonEncode(map));
    if (bytes.length > maxDecodedBytes) {
      throw const FormatException('Bookmarklet payload is too large.');
    }
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  static BookmarkletPayload decodePayload(String encoded) {
    final clean = encoded.trim();
    if (clean.isEmpty) {
      throw const FormatException('Empty bookmarklet payload.');
    }
    if (clean.length > maxEncodedChars) {
      throw const FormatException('Bookmarklet payload is too large.');
    }

    try {
      final normalized = base64Url.normalize(clean);
      final bytes = base64Url.decode(normalized);
      if (bytes.length > maxDecodedBytes) {
        throw const FormatException('Decoded bookmarklet payload is too large.');
      }

      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON object.');
      }

      final rawBody = decoded['b'];
      if (rawBody is! String || rawBody.trim().isEmpty) {
        throw const FormatException('Missing text content.');
      }

      final rawTitle = decoded['t'];
      final rawUrl = decoded['u'];
      final rawSource = decoded['s'];
      final rawLang = decoded['l'];

      var sourceUrl = '';
      if (rawUrl is String && rawUrl.trim().isNotEmpty) {
        sourceUrl = PublicUrlValidator.validate(rawUrl).toString();
      }

      String? languageCode;
      if (rawLang is String && rawLang.trim().isNotEmpty) {
        final primary = rawLang.trim().split(RegExp(r'[-_]')).first.toLowerCase();
        if (RegExp(r'^[a-z]{2,3}$').hasMatch(primary)) {
          languageCode = primary;
        }
      }

      final title = (rawTitle is String && rawTitle.trim().isNotEmpty)
          ? rawTitle.trim()
          : (sourceUrl.isNotEmpty
              ? Uri.parse(sourceUrl).host.replaceFirst(RegExp(r'^www\.'), '')
              : 'Imported Text');

      final sourceName = (rawSource is String && rawSource.trim().isNotEmpty)
          ? rawSource.trim()
          : (sourceUrl.isNotEmpty
              ? Uri.parse(sourceUrl).host.replaceFirst(RegExp(r'^www\.'), '')
              : null);

      return BookmarkletPayload(
        title: title,
        body: rawBody.trim(),
        sourceUrl: sourceUrl,
        sourceName: sourceName,
        languageCode: languageCode,
      );
    } on FormatException {
      rethrow;
    } on UrlImportException {
      rethrow;
    } catch (_) {
      throw const FormatException('Invalid bookmarklet payload.');
    }
  }

  /// Strips query parameters, hash fragments, and trailing `index.html` from a
  /// web app base URI while ensuring a single trailing slash.
  static String normalizeAppBaseUri(Uri uri) {
    var path = uri.path;
    if (path.isEmpty) {
      path = '/';
    } else if (!path.startsWith('/')) {
      path = '/$path';
    }
    if (path.toLowerCase().endsWith('/index.html')) {
      path = path.substring(0, path.length - 'index.html'.length);
    }
    if (!path.endsWith('/')) {
      path = '$path/';
    }
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: path,
    ).toString();
  }

  /// Normalizes a raw web app base URL string into a fragment-free base URL
  /// ending with `/`.
  static String normalizeAppBaseUrl(String rawBaseUrl) {
    final trimmed = rawBaseUrl.trim();
    final parsed = Uri.tryParse(trimmed);
    if (parsed == null || !parsed.hasScheme || parsed.host.isEmpty) {
      return ShareCodec.defaultWebBaseUrl;
    }
    return normalizeAppBaseUri(parsed);
  }

  /// Generates a self-contained client-side JavaScript bookmarklet that sends
  /// selected text or main article prose to GapLingo solely via URL fragment.
  static String buildBookmarkletScript({
    String appBaseUrl = ShareCodec.defaultWebBaseUrl,
  }) {
    final normalizedBase = normalizeAppBaseUrl(appBaseUrl);
    final safeBaseJson = jsonEncode(normalizedBase);

    return 'javascript:(function(){'
        'var s=window.getSelection?String(window.getSelection()).trim():"";'
        'var b=s.length>=40?s:"";'
        'if(!b){'
        'var clean=function(el){'
        'if(!el){return"";}'
        'var c=el.cloneNode(true);'
        'c.querySelectorAll("script,style,noscript,template,nav,header,footer,aside,svg,iframe,figure,figcaption,[role=menu],[role=menubar],[role=toolbar],[role=dialog],[role=complementary]").forEach(function(e){e.remove();});'
        'c.querySelectorAll("form").forEach(function(e){if(!e.querySelector("article,main,[role=main],[itemprop=articleBody],[itemprop=articlebody]")&&e.querySelectorAll("p").length<3){e.remove();}});'
        'var grab=function(sel){return Array.from(c.querySelectorAll(sel)).map(function(e){return(e.textContent||"").replace(/\\s+/g," ").trim();}).filter(function(x){return x.length>0;});};'
        'var ps=grab("p,blockquote,h2,h3");'
        'if(!ps.length){ps=grab("p,blockquote,h2,h3,li");}'
        'return(ps.length?ps.join("\\n\\n"):(c.textContent||"").replace(/\\s+/g," ")).trim();'
        '};'
        'var best="";'
        'document.querySelectorAll("[itemprop=articleBody],[itemprop=articlebody]").forEach(function(el){'
        'var t=clean(el);'
        'if(t.length>best.length){best=t;}'
        '});'
        'if(best.length<80){'
        'document.querySelectorAll("article,main,[role=main]").forEach(function(el){'
        'var t=clean(el);'
        'if(t.length>best.length){best=t;}'
        '});'
        '}'
        'b=best.length>=80?best:clean(document.body);'
        '}'
        'if(b.length>$maxScriptBodyChars){b=b.slice(0,$maxScriptBodyChars);}'
        'var m=function(sel){var el=document.querySelector(sel);return el&&el.content?el.content.trim():"";};'
        'var title=m("meta[property=\\"og:title\\"]")||document.title||location.hostname;'
        'var site=m("meta[property=\\"og:site_name\\"]")||location.hostname.replace(/^www\\./,"");'
        'var lang=(document.documentElement&&document.documentElement.lang?document.documentElement.lang:"").split(/[-_]/)[0].toLowerCase();'
        'var encode=function(txt){'
        'var p={t:title,b:txt,u:location.href,s:site,l:lang};'
        'var bytes=new TextEncoder().encode(JSON.stringify(p));'
        'var bin="";for(var i=0;i<bytes.length;i++){bin+=String.fromCharCode(bytes[i]);}'
        'return btoa(bin).replace(/\\+/g,"-").replace(/\\//g,"_").replace(/=+\$/,"");'
        '};'
        'var enc=encode(b);'
        'while(enc.length>$_maxEncodedScriptChars&&b.length>200){b=b.slice(0,Math.floor(b.length*0.8));enc=encode(b);}'
        'var target=$safeBaseJson+"#/import-text?b="+enc;'
        'window.open(target,"_blank","noopener");'
        '})();';
  }

  /// Builds the GapLingo URL prefix used by the iOS Share Sheet Shortcut.
  static String buildIosShortcutUrlTemplate({
    String appBaseUrl = ShareCodec.defaultWebBaseUrl,
  }) {
    final normalizedBase = normalizeAppBaseUrl(appBaseUrl);
    return '$normalizedBase#/import-text?autoFetch=1&url=';
  }

  /// Cleans shared text while preserving paragraph breaks (`\n\n`).
  static String _cleanRemainingSharedText(String input) {
    final normalizedNewlines =
        input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final cleanedLines = normalizedNewlines
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]+'), ' ').trim());
    return cleanedLines
        .join('\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  /// Extracts a public HTTP(S) URL from Web Share Target or Android ACTION_SEND
  /// inputs, where Chrome often embeds the URL inside [text].
  static ({String? url, String? text}) extractUrlFromSharedInput({
    String? url,
    String? text,
  }) {
    final trimmedUrl = url?.trim() ?? '';
    if (trimmedUrl.isNotEmpty) {
      final parsed = Uri.tryParse(trimmedUrl);
      if (parsed != null &&
          (parsed.scheme == 'http' || parsed.scheme == 'https') &&
          parsed.host.isNotEmpty) {
        final strippedText = _cleanRemainingSharedText(
          (text ?? '').replaceAll(_urlInTextRegex, ''),
        );
        return (
          url: trimmedUrl,
          text: strippedText.length >= 40 ? strippedText : null,
        );
      }
    }

    final trimmedText = text?.trim() ?? '';
    if (trimmedText.isEmpty) {
      return (url: null, text: null);
    }

    final match = _urlInTextRegex.firstMatch(trimmedText);
    if (match == null) {
      final cleaned = _cleanRemainingSharedText(trimmedText);
      return (url: null, text: cleaned.isNotEmpty ? cleaned : null);
    }

    var matchedUrl = match.group(0)!;
    while (matchedUrl.isNotEmpty &&
        RegExp(r'[.,;:!?)\]]').hasMatch(matchedUrl[matchedUrl.length - 1])) {
      matchedUrl = matchedUrl.substring(0, matchedUrl.length - 1);
    }

    final remaining = _cleanRemainingSharedText(
      trimmedText.replaceFirst(match.group(0)!, ''),
    );

    return (
      url: matchedUrl,
      text: remaining.length >= 40 ? remaining : null,
    );
  }
}
