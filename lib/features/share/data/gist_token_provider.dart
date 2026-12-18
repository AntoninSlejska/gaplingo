import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/preferences/app_preferences.dart';

class GithubGistTokenNotifier extends Notifier<String?> {
  static const _kGithubGistToken = 'github_gist_token';

  @override
  String? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_kGithubGistToken)?.trim();
    return (raw == null || raw.isEmpty) ? null : raw;
  }

  Future<void> setToken(String? token) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final clean = token?.trim();
    if (clean == null || clean.isEmpty) {
      await prefs.remove(_kGithubGistToken);
      state = null;
    } else {
      await prefs.setString(_kGithubGistToken, clean);
      state = clean;
    }
  }
}

final githubGistTokenProvider =
    NotifierProvider<GithubGistTokenNotifier, String?>(
  GithubGistTokenNotifier.new,
);
