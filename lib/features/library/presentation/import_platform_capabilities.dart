import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ImportHelperMode {
  androidNative,
  iosNative,
  androidWeb,
  iosWeb,
  desktopWeb,
}

class ImportPlatformCapabilities {
  const ImportPlatformCapabilities({
    required this.isWeb,
    required this.targetPlatform,
    this.iosShortcutUrl,
  });

  final bool isWeb;
  final TargetPlatform targetPlatform;
  final String? iosShortcutUrl;

  ImportHelperMode get helperMode {
    if (isWeb) {
      return switch (targetPlatform) {
        TargetPlatform.iOS => ImportHelperMode.iosWeb,
        TargetPlatform.android => ImportHelperMode.androidWeb,
        _ => ImportHelperMode.desktopWeb,
      };
    }
    return switch (targetPlatform) {
      TargetPlatform.android => ImportHelperMode.androidNative,
      TargetPlatform.iOS => ImportHelperMode.iosNative,
      _ => ImportHelperMode.desktopWeb,
    };
  }

  bool get hasIosShortcutUrl => (iosShortcutUrl?.trim().isNotEmpty ?? false);
}

final importPlatformCapabilitiesProvider =
    Provider<ImportPlatformCapabilities>((ref) {
  const shortcutUrl = String.fromEnvironment('IOS_SHORTCUT_URL');
  return ImportPlatformCapabilities(
    isWeb: kIsWeb,
    targetPlatform: defaultTargetPlatform,
    iosShortcutUrl: shortcutUrl.trim().isEmpty ? null : shortcutUrl.trim(),
  );
});
