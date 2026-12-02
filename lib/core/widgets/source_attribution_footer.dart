import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Displays selectable source attribution and an external clickable/copyable
/// link when [sourceUrl] uses an `http` or `https` scheme.
class SourceAttributionFooter extends StatelessWidget {
  const SourceAttributionFooter({
    super.key,
    required this.sourceName,
    required this.license,
    this.sourceUrl,
    this.onLaunchUrl,
  });

  final String sourceName;
  final String license;
  final String? sourceUrl;

  /// Optional override for launching external links, primarily for testing.
  final Future<bool> Function(Uri uri)? onLaunchUrl;

  static Uri? parseExternalHttpUri(String? rawUrl) {
    final trimmed = rawUrl?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return null;
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return null;
    return uri;
  }

  Future<void> _openExternalUrl(BuildContext context, Uri uri) async {
    final launcher = onLaunchUrl ?? _defaultLaunchUrl;
    await launcher(uri);
  }

  static Future<bool> _defaultLaunchUrl(Uri uri) {
    return launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  }

  Future<void> _copyUrl(BuildContext context, String url, AppLocalizations l10n) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(l10n.sourceLinkCopied),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final readingTheme = context.readingTheme;
    final externalUri = parseExternalHttpUri(sourceUrl);
    final displayUrl = externalUri?.toString();

    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.readerSourceAttribution(sourceName, license),
            style: theme.textTheme.bodySmall?.copyWith(
              color: readingTheme.paperMuted,
            ),
          ),
          if (externalUri != null && displayUrl != null) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Tooltip(
                    message: l10n.sourceOpenLink,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => _openExternalUrl(context, externalUri),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                displayUrl,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  decoration: TextDecoration.underline,
                                  decorationColor: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.open_in_new_rounded,
                              size: 14,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: l10n.sourceCopyLink,
                  icon: Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: readingTheme.paperMuted,
                  ),
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: const EdgeInsets.all(6),
                  onPressed: () => _copyUrl(context, displayUrl, l10n),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
