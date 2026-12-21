import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import '../data/gist_share_service.dart';
import '../data/gist_token_provider.dart';
import '../data/share_repository.dart';

class ShareCollectionSheet extends ConsumerStatefulWidget {
  const ShareCollectionSheet({
    super.key,
    required this.collectionId,
    required this.title,
  });

  final int collectionId;
  final String title;

  @override
  ConsumerState<ShareCollectionSheet> createState() =>
      _ShareCollectionSheetState();
}

class _ShareCollectionSheetState extends ConsumerState<ShareCollectionSheet> {
  final _tokenController = TextEditingController();
  bool _rememberToken = true;
  bool _isPublic = false;
  bool _rightsConfirmed = false;
  bool _publishing = false;
  String? _errorMessage;
  GistPublishResult? _result;

  @override
  void initState() {
    super.initState();
    final savedToken = ref.read(githubGistTokenProvider);
    if (savedToken != null) {
      _tokenController.text = savedToken;
    }
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _publishGist() async {
    final l10n = AppLocalizations.of(context);
    final token = _tokenController.text.trim();
    if (token.isEmpty) {
      setState(() {
        _errorMessage = l10n.shareGistTokenRequired;
      });
      return;
    }

    setState(() {
      _publishing = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(shareRepositoryProvider);
      final gistService = ref.read(gistShareServiceProvider);
      final payload = await repo.buildCollectionPayload(
        collectionId: widget.collectionId,
      );

      final result = await gistService.publishCollectionToGist(
        payload: payload,
        token: token,
        isPublic: _isPublic,
      );

      if (_rememberToken) {
        await ref.read(githubGistTokenProvider.notifier).setToken(token);
      } else {
        await ref.read(githubGistTokenProvider.notifier).setToken(null);
      }

      if (!mounted) return;
      setState(() {
        _publishing = false;
        _result = result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _publishing = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _copyCollectionJson() async {
    final l10n = AppLocalizations.of(context);
    try {
      final payload = await ref
          .read(shareRepositoryProvider)
          .buildCollectionPayload(collectionId: widget.collectionId);
      final json = const JsonEncoder.withIndent('  ').convert(payload.toJson());
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.shareJsonCopied)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.toString());
    }
  }

  Future<void> _copyText(String text, String feedback) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(feedback)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final savedToken = ref.watch(githubGistTokenProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.share_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.shareCollectionTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.shareCollectionSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (_result != null) ...[
                SelectableText(
                  _result!.shareUrl,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () => _copyText(
                    _result!.shareUrl,
                    l10n.shareLinkCopied,
                  ),
                  icon: const Icon(Icons.copy_rounded),
                  label: Text(l10n.shareCopyLink),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(_result!.htmlUrl),
                    mode: LaunchMode.externalApplication,
                    webOnlyWindowName: '_blank',
                  ),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.shareGistUrlLabel),
                ),
              ] else ...[
                TextField(
                  controller: _tokenController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: l10n.shareGistTokenLabel,
                    hintText: l10n.shareGistTokenHint,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 4),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.shareGistRememberToken),
                  value: _rememberToken,
                  onChanged: (v) =>
                      setState(() => _rememberToken = v ?? true),
                ),
                if (savedToken != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () async {
                        await ref
                            .read(githubGistTokenProvider.notifier)
                            .setToken(null);
                        if (!mounted) return;
                        _tokenController.clear();
                      },
                      child: Text(l10n.shareGistClearToken),
                    ),
                  ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.shareGistPublicToggle),
                  value: _isPublic,
                  onChanged: (v) => setState(() => _isPublic = v),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _rightsConfirmed,
                  onChanged: (v) =>
                      setState(() => _rightsConfirmed = v ?? false),
                  title: Text(
                    l10n.shareRightsConfirmationLabel,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: (_publishing || !_rightsConfirmed)
                      ? null
                      : _publishGist,
                  icon: _publishing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_upload_outlined),
                  label: Text(l10n.shareGistPublishButton),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 10),
                Text(
                  l10n.shareGistManualHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            _rightsConfirmed ? _copyCollectionJson : null,
                        icon: const Icon(Icons.copy_all_outlined),
                        label: Text(l10n.shareCopyJson),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => launchUrl(
                          GistShareService.newGistUri,
                          mode: LaunchMode.externalApplication,
                          webOnlyWindowName: '_blank',
                        ),
                        icon: const Icon(Icons.open_in_new),
                        label: Text(l10n.shareGistOpenManual),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
