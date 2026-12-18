import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/share_payload.dart';

class GistPublishResult {
  const GistPublishResult({
    required this.gistId,
    required this.htmlUrl,
    required this.shareUrl,
  });

  final String gistId;
  final String htmlUrl;
  final String shareUrl;
}

class GistShareException implements Exception {
  const GistShareException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GistShareService {
  GistShareService(this._dio);

  static const String collectionFileName = 'gaplingo-collection.json';
  static final Uri newGistUri = Uri.parse('https://gist.github.com/');

  final Dio _dio;

  Future<SharedCollectionPayload> fetchCollectionFromGist(String gistId) async {
    final cleanId = gistId.trim();
    if (!ShareCodec.isValidGistId(cleanId)) {
      throw const GistShareException('Invalid GitHub Gist ID.');
    }

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://api.github.com/gists/$cleanId',
        options: Options(
          headers: const {'Accept': 'application/vnd.github+json'},
        ),
      );
      final data = response.data;
      if (data == null) {
        throw const GistShareException('Empty response from GitHub Gist API.');
      }

      final files = data['files'];
      if (files is! Map<String, dynamic> || files.isEmpty) {
        throw const GistShareException('This Gist contains no files.');
      }

      Map<String, dynamic>? targetFile;
      if (files[collectionFileName] is Map<String, dynamic>) {
        targetFile = files[collectionFileName] as Map<String, dynamic>;
      } else {
        for (final entry in files.entries) {
          if (entry.key.toLowerCase().endsWith('.json') &&
              entry.value is Map<String, dynamic>) {
            targetFile = entry.value as Map<String, dynamic>;
            break;
          }
        }
        targetFile ??= files.values
            .whereType<Map<String, dynamic>>()
            .firstOrNull;
      }

      if (targetFile == null) {
        throw const GistShareException('No readable file found in this Gist.');
      }

      String? rawContent = targetFile['content'] as String?;
      final truncated = targetFile['truncated'] == true;
      final rawUrl = targetFile['raw_url'] as String?;
      if ((truncated || rawContent == null || rawContent.trim().isEmpty) &&
          rawUrl != null &&
          rawUrl.isNotEmpty) {
        final parsedRawUrl = Uri.tryParse(rawUrl);
        if (parsedRawUrl == null ||
            parsedRawUrl.scheme != 'https' ||
            parsedRawUrl.host.toLowerCase() != 'gist.githubusercontent.com') {
          throw const GistShareException('Unexpected GitHub Gist raw URL host.');
        }
        final rawResponse = await _dio.get<String>(
          parsedRawUrl.toString(),
          options: Options(responseType: ResponseType.plain),
        );
        rawContent = rawResponse.data;
      }

      if (rawContent == null || rawContent.trim().isEmpty) {
        throw const GistShareException('The Gist file is empty.');
      }
      if (rawContent.length > ShareCodec.maxCollectionJsonBytes) {
        throw const GistShareException('The Gist collection file is too large.');
      }

      final decoded = jsonDecode(rawContent);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON object in Gist.');
      }
      return SharedCollectionPayload.fromJson(decoded);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404) {
        throw const GistShareException('GitHub Gist not found.');
      }
      throw GistShareException(
        'Failed to load GitHub Gist${status != null ? ' (HTTP $status)' : ''}.',
      );
    } on FormatException catch (e) {
      throw GistShareException('Invalid collection format: ${e.message}');
    }
  }

  Future<GistPublishResult> publishCollectionToGist({
    required SharedCollectionPayload payload,
    required String token,
    bool isPublic = false,
  }) async {
    final cleanToken = token.trim();
    if (cleanToken.isEmpty) {
      throw const GistShareException('A GitHub personal access token is required.');
    }

    try {
      final encodedJson = const JsonEncoder.withIndent('  ').convert(
        payload.toJson(),
      );
      final response = await _dio.post<Map<String, dynamic>>(
        'https://api.github.com/gists',
        data: {
          'description': 'GapLingo Collection: ${payload.title}',
          'public': isPublic,
          'files': {
            collectionFileName: {
              'content': encodedJson,
            },
          },
        },
        options: Options(
          headers: {
            'Accept': 'application/vnd.github+json',
            'Authorization': 'Bearer $cleanToken',
          },
        ),
      );

      final data = response.data;
      final gistId = data?['id'] as String?;
      final htmlUrl = data?['html_url'] as String?;
      if (gistId == null || gistId.isEmpty) {
        throw const GistShareException('GitHub did not return a Gist ID.');
      }
      return GistPublishResult(
        gistId: gistId,
        htmlUrl: htmlUrl ?? 'https://gist.github.com/$gistId',
        shareUrl: ShareCodec.buildGistShareUrl(gistId),
      );
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) {
        throw const GistShareException(
          'GitHub rejected the token. Check that it has the gist scope.',
        );
      }
      throw GistShareException(
        'Failed to create GitHub Gist${status != null ? ' (HTTP $status)' : ''}.',
      );
    }
  }
}

final gistShareServiceProvider = Provider<GistShareService>((ref) {
  return GistShareService(ref.watch(dioProvider));
});
