import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';

/// Build-time application version information.
class AppVersionInfo {
  AppVersionInfo._();

  static const String defaultVersion = 'v1.0.0-beta.3';

  static const String _envVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: defaultVersion,
  );

  static const String distributionChannel = String.fromEnvironment(
    'DISTRIBUTION_CHANNEL',
    defaultValue: 'github',
  );

  /// Returns `true` for builds distributed through Google Play Store.
  static bool get isPlayStoreBuild => distributionChannel == 'play';

  /// Returns the build-time injected version or [defaultVersion].
  static String get currentVersion {
    final trimmed = _envVersion.trim();
    return trimmed.isEmpty ? defaultVersion : trimmed;
  }
}

/// Comparison result between the installed version and the latest GitHub release.
enum ReleaseComparison {
  upToDate,
  updateAvailable,
  devBuild,
}

/// Metadata describing the latest non-draft GitHub release.
class RemoteReleaseInfo {
  const RemoteReleaseInfo({
    required this.tagName,
    required this.htmlUrl,
    this.name,
    this.isPrerelease = false,
    this.publishedAt,
  });

  final String tagName;
  final Uri htmlUrl;
  final String? name;
  final bool isPrerelease;
  final DateTime? publishedAt;
}

/// Fetches release metadata from GitHub Releases API.
class AppReleaseService {
  AppReleaseService({required this.dio});

  static const String releasesApiUrl =
      'https://api.github.com/repos/AntoninSlejska/gaplingo/releases';

  static final Uri releasesPageUri =
      Uri.parse('https://github.com/AntoninSlejska/gaplingo/releases');

  final Dio dio;

  /// Fetches the most recent non-draft release (including pre-releases).
  ///
  /// Uses `/releases` instead of `/releases/latest` because GitHub's
  /// `/releases/latest` endpoint omits pre-releases. Returns `null` on errors.
  Future<RemoteReleaseInfo?> fetchLatestRelease() async {
    try {
      final response = await dio.get<dynamic>(
        releasesApiUrl,
        queryParameters: const <String, dynamic>{'per_page': 5},
      );
      final data = response.data;
      if (data is! List) return null;

      for (final rawItem in data) {
        if (rawItem is! Map) continue;
        final item = Map<String, dynamic>.from(rawItem);
        if (item['draft'] == true) continue;

        final rawTag = item['tag_name'];
        if (rawTag is! String) continue;
        final tagName = rawTag.trim();
        if (tagName.isEmpty) continue;

        final rawUrl = item['html_url'];
        final parsedUrl = rawUrl is String ? Uri.tryParse(rawUrl.trim()) : null;
        final htmlUrl =
            (parsedUrl != null && parsedUrl.hasScheme) ? parsedUrl : releasesPageUri;

        final rawName = item['name'];
        final name = rawName is String && rawName.trim().isNotEmpty
            ? rawName.trim()
            : null;

        final rawPublished = item['published_at'];
        final publishedAt =
            rawPublished is String ? DateTime.tryParse(rawPublished) : null;

        return RemoteReleaseInfo(
          tagName: tagName,
          htmlUrl: htmlUrl,
          name: name,
          isPrerelease: item['prerelease'] == true,
          publishedAt: publishedAt,
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Compares [current] app version against [latest] release tag.
  static ReleaseComparison compareVersions(String current, String latest) {
    final normalizedCurrent = _normalizeVersion(current);
    final normalizedLatest = _normalizeVersion(latest);

    if (normalizedCurrent == normalizedLatest) {
      return ReleaseComparison.upToDate;
    }
    if (normalizedCurrent.startsWith('$normalizedLatest-dev.') ||
        normalizedCurrent.startsWith('$normalizedLatest+')) {
      return ReleaseComparison.devBuild;
    }
    return ReleaseComparison.updateAvailable;
  }

  static String _normalizeVersion(String version) {
    final trimmed = version.trim();
    if (trimmed.length > 1 &&
        (trimmed.startsWith('v') || trimmed.startsWith('V'))) {
      return trimmed.substring(1);
    }
    return trimmed;
  }
}

final currentAppVersionProvider =
    Provider<String>((ref) => AppVersionInfo.currentVersion);

final isPlayStoreBuildProvider =
    Provider<bool>((ref) => AppVersionInfo.isPlayStoreBuild);

final appReleaseServiceProvider = Provider<AppReleaseService>(
  (ref) => AppReleaseService(dio: ref.watch(dioProvider)),
);

final latestReleaseProvider = FutureProvider<RemoteReleaseInfo?>(
  (ref) => ref.watch(appReleaseServiceProvider).fetchLatestRelease(),
);
