import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/supported_languages.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/preferences/app_preferences.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/readability_estimator.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';
import '../../../l10n/app_localizations.dart';
import '../../discover/data/bookmarklet_import.dart';
import '../../discover/data/clipboard_import_parser.dart';
import '../../discover/data/public_url_validator.dart';
import '../../discover/data/url_import_service.dart';
import '../../discover/domain/text_source_adapter.dart';
import '../../share/domain/share_payload.dart';
import 'import_platform_capabilities.dart';

class ImportTextScreen extends ConsumerStatefulWidget {
  const ImportTextScreen({
    super.key,
    this.initialCollectionId,
    this.initialUrl,
    this.initialTitle,
    this.initialBody,
    this.bookmarkletPayload,
    this.autoFetch = false,
  });

  final int? initialCollectionId;
  final String? initialUrl;
  final String? initialTitle;
  final String? initialBody;
  final String? bookmarkletPayload;
  final bool autoFetch;

  @override
  ConsumerState<ImportTextScreen> createState() => _ImportTextScreenState();
}

class _ImportTextScreenState extends ConsumerState<ImportTextScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fetchUrlController = TextEditingController();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _sourceController = TextEditingController();
  final _urlController = TextEditingController();

  static const Set<String> _fallbackLanguageCodes =
      SupportedLanguages.fallbackTargetLanguageCodes;

  CefrLevel _selectedLevel = CefrLevel.b1;
  String? _selectedLanguageCode;
  bool _manualLanguageOverride = false;
  bool _manualOverride = false;
  bool _fetchingUrl = false;
  bool _saving = false;
  bool _showCorsHelp = false;
  String? _urlFetchError;
  String? _fetchedLicense;
  String? _fetchedAuthor;
  bool _pendingBookmarkletInvalidError = false;
  RemoteTextFull? _fetchedCollection;

  @override
  void initState() {
    super.initState();
    _applyInitialInputs();
  }

  @override
  void didUpdateWidget(covariant ImportTextScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bookmarkletPayload != widget.bookmarkletPayload ||
        oldWidget.initialUrl != widget.initialUrl ||
        oldWidget.initialTitle != widget.initialTitle ||
        oldWidget.initialBody != widget.initialBody) {
      setState(() {
        _fetchUrlController.clear();
        _titleController.clear();
        _bodyController.clear();
        _sourceController.clear();
        _urlController.clear();
        _urlFetchError = null;
        _showCorsHelp = false;
        _fetchedCollection = null;
        _fetchedLicense = null;
        _fetchedAuthor = null;
        _manualOverride = false;
        _selectedLanguageCode = null;
        _manualLanguageOverride = false;
        _pendingBookmarkletInvalidError = false;
        _applyInitialInputs();
        if (_pendingBookmarkletInvalidError) {
          _pendingBookmarkletInvalidError = false;
          _urlFetchError = AppLocalizations.of(context).importBookmarkletInvalid;
        }
      });
    }
  }

  void _applyInitialInputs() {
    final rawBookmarklet = widget.bookmarkletPayload?.trim() ?? '';
    if (rawBookmarklet.isNotEmpty) {
      try {
        final payload = BookmarkletImport.decodePayload(rawBookmarklet);
        _titleController.text = payload.title;
        _bodyController.text = payload.body;
        if (payload.sourceName != null && payload.sourceName!.isNotEmpty) {
          _sourceController.text = payload.sourceName!;
        }
        if (payload.sourceUrl.isNotEmpty) {
          _urlController.text = payload.sourceUrl;
          _fetchUrlController.text = payload.sourceUrl;
        }
        _fetchedLicense = UrlImportService.personalStudyLicense;
        _applyDetectedLanguage(payload.languageCode);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _updateEstimatedLevel();
        });
      } catch (_) {
        _pendingBookmarkletInvalidError = true;
      }
      return;
    }

    final shared = BookmarkletImport.extractUrlFromSharedInput(
      url: widget.initialUrl,
      text: widget.initialBody,
    );
    final rawTitle = widget.initialTitle?.trim() ?? '';
    if (rawTitle.isNotEmpty) {
      _titleController.text = rawTitle;
    }
    if (shared.text != null && shared.text!.isNotEmpty) {
      if (_titleController.text.trim().isEmpty) {
        final inferred = ClipboardImportParser.inferTitleFromBody(shared.text!);
        _titleController.text = inferred.title;
        _bodyController.text = inferred.body;
      } else {
        _bodyController.text = shared.text!;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _updateEstimatedLevel();
      });
    }
    if (shared.url != null && shared.url!.isNotEmpty) {
      _fetchUrlController.text = shared.url!;
      _urlController.text = shared.url!;
      if (_sourceController.text.trim().isEmpty) {
        final host = Uri.tryParse(shared.url!)
            ?.host
            .replaceFirst(RegExp(r'^www\.'), '');
        if (host != null && host.isNotEmpty) {
          _sourceController.text = host;
        }
      }
      if (widget.autoFetch && (shared.text == null || shared.text!.isEmpty)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_fetchingUrl) {
            _fetchFromUrl();
          }
        });
      }
    }

    if (widget.initialCollectionId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted || _manualLanguageOverride) return;
        final col = await ref
            .read(appDatabaseProvider)
            .getCollectionById(widget.initialCollectionId!);
        if (!mounted || col == null || _manualLanguageOverride) return;
        setState(() => _selectedLanguageCode = col.languageCode);
      });
    }
  }

  String _resolveLanguageCode(
    String defaultLang,
    Map<String, LanguagePack> packs,
  ) {
    final selected = _selectedLanguageCode;
    if (selected != null &&
        (packs.isEmpty
            ? _fallbackLanguageCodes.contains(selected)
            : packs.containsKey(selected))) {
      return selected;
    }
    return defaultLang;
  }

  void _applyDetectedLanguage(String? candidate) {
    if (_manualLanguageOverride || candidate == null) return;
    final normalized =
        candidate.trim().split(RegExp(r'[-_]')).first.toLowerCase();
    if (normalized.isEmpty) return;
    final packs = ref.read(languagePacksProvider).valueOrNull ?? const {};
    final isSupported = packs.isEmpty
        ? _fallbackLanguageCodes.contains(normalized)
        : packs.containsKey(normalized);
    if (isSupported) {
      _selectedLanguageCode = normalized;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pendingBookmarkletInvalidError) {
      _pendingBookmarkletInvalidError = false;
      _urlFetchError = AppLocalizations.of(context).importBookmarkletInvalid;
    }
  }

  @override
  void dispose() {
    _fetchUrlController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    _sourceController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  void _updateEstimatedLevel() {
    if (_manualOverride) return;
    final text = _bodyController.text;
    if (text.trim().length < 20) return;

    final defaultLang = ref.read(appPreferencesProvider).targetLanguageCode;
    final packs = ref.read(languagePacksProvider).valueOrNull ?? const {};
    final lang = _resolveLanguageCode(defaultLang, packs);
    final pack = packs[lang];
    final estimated = ReadabilityEstimator.estimateCefr(
      text,
      metric: pack?.readabilityMetric ?? 'lix',
      abbreviations: pack?.abbreviations ?? const [],
    );
    if (estimated != _selectedLevel) {
      setState(() => _selectedLevel = estimated);
    }
  }

  String _mapUrlImportError(
    AppLocalizations l10n,
    UrlImportException e,
    ImportPlatformCapabilities capabilities,
  ) {
    return switch (e.kind) {
      UrlImportErrorKind.invalidUrl => l10n.importInvalidUrl,
      UrlImportErrorKind.privateNetworkBlocked => l10n.importPrivateUrlBlocked,
      UrlImportErrorKind.paywallOrLoginRequired => l10n.importPaywallOrLoginError,
      UrlImportErrorKind.corsBlocked =>
        capabilities.helperMode == ImportHelperMode.desktopWeb
            ? l10n.importCorsBlockedError
            : l10n.importCorsBlockedMobileError,
      UrlImportErrorKind.unsupportedContentType =>
        l10n.importUnsupportedContentError,
      UrlImportErrorKind.responseTooLarge => l10n.importResponseTooLargeError,
      UrlImportErrorKind.emptyContent => l10n.importEmptyContentError,
      UrlImportErrorKind.networkError => l10n.importFetchError,
    };
  }

  Future<void> _pasteFromClipboard() async {
    final l10n = AppLocalizations.of(context);
    ClipboardData? data;
    try {
      data = await Clipboard.getData(Clipboard.kTextPlain);
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.importClipboardEmpty)));
      return;
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.importClipboardEmpty)));
      return;
    }
    if (!mounted) return;
    final parsed = ClipboardImportParser.parse(data?.text);
    switch (parsed.kind) {
      case ClipboardImportKind.empty:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.importClipboardEmpty)));
        return;
      case ClipboardImportKind.tooShort:
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.importClipboardTooShort)));
        return;
      case ClipboardImportKind.url:
        setState(() {
          _fetchUrlController.text = parsed.url!;
          _urlController.text = parsed.url!;
          if (_titleController.text.trim().isEmpty &&
              parsed.suggestedTitle != null &&
              parsed.suggestedTitle!.isNotEmpty) {
            _titleController.text = parsed.suggestedTitle!;
          }
          if (_sourceController.text.trim().isEmpty &&
              parsed.sourceName != null &&
              parsed.sourceName!.isNotEmpty) {
            _sourceController.text = parsed.sourceName!;
          }
        });
        await _fetchFromUrl();
        return;
      case ClipboardImportKind.articleText:
        setState(() {
          _bodyController.text = parsed.body!;
          if (_titleController.text.trim().isEmpty &&
              parsed.suggestedTitle != null &&
              parsed.suggestedTitle!.isNotEmpty) {
            _titleController.text = parsed.suggestedTitle!;
          }
          if (parsed.url != null && parsed.url!.isNotEmpty) {
            _urlController.text = parsed.url!;
            _fetchUrlController.text = parsed.url!;
          }
          if (_sourceController.text.trim().isEmpty &&
              parsed.sourceName != null &&
              parsed.sourceName!.isNotEmpty) {
            _sourceController.text = parsed.sourceName!;
          }
          _urlFetchError = null;
          _showCorsHelp = false;
          _fetchedCollection = null;
          _fetchedAuthor = null;
          _fetchedLicense = null;
          _manualOverride = false;
        });
        _updateEstimatedLevel();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.importClipboardPastedText)),
          );
        return;
    }
  }

  Future<void> _fetchFromUrl() async {
    final l10n = AppLocalizations.of(context);
    final capabilities = ref.read(importPlatformCapabilitiesProvider);
    final raw = _fetchUrlController.text.trim();
    try {
      PublicUrlValidator.validate(raw);
    } on FormatException {
      setState(() {
        _urlFetchError = l10n.importInvalidUrl;
        _showCorsHelp = false;
      });
      return;
    } on UrlImportException catch (e) {
      setState(() {
        _urlFetchError = _mapUrlImportError(l10n, e, capabilities);
        _showCorsHelp = e.kind == UrlImportErrorKind.corsBlocked;
      });
      return;
    }

    setState(() {
      _fetchingUrl = true;
      _urlFetchError = null;
      _showCorsHelp = false;
      _fetchedCollection = null;
      _fetchedLicense = null;
      _fetchedAuthor = null;
    });

    final defaultLang = ref.read(appPreferencesProvider).targetLanguageCode;
    final packs = ref.read(languagePacksProvider).valueOrNull ?? const {};
    final fallbackLang = _resolveLanguageCode(defaultLang, packs);
    final service = ref.read(urlImportServiceProvider);

    try {
      final fetched = await service.fetchArticleFromUrl(
        rawUrl: raw,
        fallbackLanguageCode: fallbackLang,
      );
      if (!mounted) return;
      _titleController.text = fetched.title;
      _bodyController.text = fetched.body;
      _sourceController.text = fetched.sourceName;
      _urlController.text = fetched.sourceUrl;
      _fetchedLicense = fetched.license;
      _fetchedAuthor = fetched.author;
      _applyDetectedLanguage(fetched.languageCode);
      _manualOverride = false;
      _updateEstimatedLevel();
      setState(() {
        _fetchingUrl = false;
        _fetchedCollection = fetched.hasChapters ? fetched : null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.importFetchSuccess)),
      );
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _fetchingUrl = false;
        _urlFetchError = l10n.importInvalidUrl;
      });
    } on UrlImportException catch (e) {
      if (!mounted) return;
      setState(() {
        _fetchingUrl = false;
        _urlFetchError = _mapUrlImportError(l10n, e, capabilities);
        _showCorsHelp = e.kind == UrlImportErrorKind.corsBlocked;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _fetchingUrl = false;
        _urlFetchError = l10n.importFetchError;
      });
    }
  }

  Future<void> _ensureOnboarded(String languageCode) async {
    final prefs = ref.read(appPreferencesProvider);
    if (prefs.hasCompletedOnboarding) return;
    final packs = ref.read(languagePacksProvider).valueOrNull;
    final normalized = ShareCodec.normalizeLanguageCode(languageCode);
    final targetLang =
        (normalized != null && packs != null && packs.containsKey(normalized))
            ? normalized
            : prefs.targetLanguageCode;
    await ref.read(appPreferencesProvider.notifier).completeOnboarding(
          uiLocaleCode: prefs.uiLocaleCode,
          targetLanguageCode: targetLang,
          cefrLevel: prefs.preferredCefrLevel,
        );
  }

  String _resolveAppBaseUrl() {
    if (kIsWeb) {
      final base = Uri.base;
      if ((base.scheme == 'http' || base.scheme == 'https') &&
          base.host.isNotEmpty) {
        return BookmarkletImport.normalizeAppBaseUri(base);
      }
    }
    return ShareCodec.defaultWebBaseUrl;
  }

  Future<void> _showBookmarkletSheet(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bookmarkletCode = BookmarkletImport.buildBookmarkletScript(
      appBaseUrl: _resolveAppBaseUrl(),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bookmark_add_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.importBookmarkletTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.importBookmarkletDescription,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.importBookmarkletSteps,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      bookmarkletCode,
                      maxLines: 4,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(
                        ClipboardData(text: bookmarkletCode),
                      );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(l10n.importBookmarkletCopied)),
                        );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: Text(l10n.importBookmarkletCopy),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showIosShortcutSheet(
    BuildContext context,
    ImportPlatformCapabilities capabilities,
  ) async {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final template = BookmarkletImport.buildIosShortcutUrlTemplate(
      appBaseUrl: _resolveAppBaseUrl(),
    );
    Uri? validatedShortcutUri;
    if (capabilities.hasIosShortcutUrl) {
      try {
        final parsed = PublicUrlValidator.validate(capabilities.iosShortcutUrl!);
        if (parsed.scheme == 'https') {
          validatedShortcutUri = parsed;
        }
      } catch (_) {
        validatedShortcutUri = null;
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.ios_share),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.importIosShortcutTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.importIosShortcutDescription,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (validatedShortcutUri != null) ...[
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () async {
                        await launchUrl(
                          validatedShortcutUri!,
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      icon: const Icon(Icons.download_outlined),
                      label: Text(l10n.importIosShortcutInstall),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    l10n.importIosShortcutSteps,
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      template,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: template));
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(l10n.importIosShortcutTemplateCopied),
                          ),
                        );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: Text(l10n.importIosShortcutCopyTemplate),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showInfoHelperSheet(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required String steps,
  }) async {
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(icon),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(title, style: theme.textTheme.titleLarge),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(steps, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAndroidPwaShareSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _showInfoHelperSheet(
      context,
      icon: Icons.share_outlined,
      title: l10n.importAndroidPwaShareTitle,
      description: l10n.importAndroidPwaShareDescription,
      steps: l10n.importAndroidPwaShareSteps,
    );
  }

  Future<void> _showAndroidNativeShareSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _showInfoHelperSheet(
      context,
      icon: Icons.share_outlined,
      title: l10n.importAndroidNativeShareTitle,
      description: l10n.importAndroidNativeShareDescription,
      steps: l10n.importAndroidNativeShareSteps,
    );
  }

  Widget? _buildPlatformHelperButton(
    BuildContext context,
    AppLocalizations l10n,
    ImportPlatformCapabilities capabilities,
  ) {
    return switch (capabilities.helperMode) {
      ImportHelperMode.desktopWeb => TextButton.icon(
          onPressed: () => _showBookmarkletSheet(context),
          icon: const Icon(Icons.bookmark_add_outlined, size: 16),
          label: Text(l10n.importBookmarkletButton),
        ),
      ImportHelperMode.iosWeb => TextButton.icon(
          onPressed: () => _showIosShortcutSheet(context, capabilities),
          icon: const Icon(Icons.ios_share, size: 16),
          label: Text(l10n.importIosShortcutButton),
        ),
      ImportHelperMode.androidWeb => TextButton.icon(
          onPressed: () => _showAndroidPwaShareSheet(context),
          icon: const Icon(Icons.share_outlined, size: 16),
          label: Text(l10n.importAndroidPwaShareButton),
        ),
      ImportHelperMode.androidNative => TextButton.icon(
          onPressed: () => _showAndroidNativeShareSheet(context),
          icon: const Icon(Icons.share_outlined, size: 16),
          label: Text(l10n.importAndroidNativeShareButton),
        ),
      ImportHelperMode.iosNative => null,
    };
  }

  Widget _buildCorsHelpActions(
    BuildContext context,
    AppLocalizations l10n,
    ImportPlatformCapabilities capabilities,
  ) {
    return switch (capabilities.helperMode) {
      ImportHelperMode.desktopWeb => OutlinedButton.icon(
          onPressed: () => _showBookmarkletSheet(context),
          icon: const Icon(Icons.bookmark_add_outlined, size: 18),
          label: Text(l10n.importBookmarkletTitle),
        ),
      ImportHelperMode.iosWeb => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _showIosShortcutSheet(context, capabilities),
              icon: const Icon(Icons.ios_share, size: 18),
              label: Text(l10n.importIosShortcutTitle),
            ),
            TextButton.icon(
              onPressed: _fetchingUrl ? null : _pasteFromClipboard,
              icon: const Icon(Icons.content_paste_go_rounded, size: 18),
              label: Text(l10n.importPasteClipboardButton),
            ),
          ],
        ),
      ImportHelperMode.androidWeb => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _showAndroidPwaShareSheet(context),
              icon: const Icon(Icons.share_outlined, size: 18),
              label: Text(l10n.importAndroidPwaShareTitle),
            ),
            TextButton.icon(
              onPressed: _fetchingUrl ? null : _pasteFromClipboard,
              icon: const Icon(Icons.content_paste_go_rounded, size: 18),
              label: Text(l10n.importPasteClipboardButton),
            ),
          ],
        ),
      _ => OutlinedButton.icon(
          onPressed: _fetchingUrl ? null : _pasteFromClipboard,
          icon: const Icon(Icons.content_paste_go_rounded, size: 18),
          label: Text(l10n.importPasteClipboardButton),
        ),
    };
  }

  void _openDestination(String path) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pushReplacement(path);
    } else {
      router.go('/library');
      router.push(path);
    }
  }

  Future<void> _saveFetchedAsCollection() async {
    final full = _fetchedCollection;
    if (full == null || _saving) return;

    setState(() => _saving = true);
    await _ensureOnboarded(full.languageCode);
    final db = ref.read(appDatabaseProvider);
    final service = ref.read(urlImportServiceProvider);
    final packs = ref.read(languagePacksProvider).valueOrNull;
    final pack = packs?[full.languageCode];

    final collectionId = await db.saveRemoteCollection(
      languageCode: full.languageCode,
      title: full.title,
      description: full.isCollectionOnly ? null : full.body.trim(),
      sourceId: full.sourceId,
      sourceName: full.sourceName,
      sourceUrl: full.sourceUrl,
      license: full.license,
      author: full.author,
      chapters: full.chapters
          .map(
            (c) => (order: c.order, title: c.title, sourceUrl: c.sourceUrl),
          )
          .toList(),
    );

    try {
      final detail = await db.watchCollectionDetail(collectionId).first;
      final first = detail?.chapters.firstOrNull;
      if (first != null &&
          !first.isDownloaded &&
          first.chapter.sourceUrl != null &&
          first.chapter.sourceUrl!.isNotEmpty) {
        final chapterFull = await service.fetchArticleFromUrl(
          rawUrl: first.chapter.sourceUrl!,
          fallbackLanguageCode: full.languageCode,
        );
        final body = chapterFull.body.trim();
        if (body.isNotEmpty) {
          final level = ReadabilityEstimator.estimateCefr(
            body,
            metric: pack?.readabilityMetric ?? 'lix',
            abbreviations: pack?.abbreviations ?? const [],
          );
          await db.saveDownloadedChapterText(
            collectionId: collectionId,
            chapterId: first.chapter.id,
            chapterOrder: first.chapter.chapterOrder,
            languageCode: full.languageCode,
            title: first.chapter.title.isNotEmpty
                ? first.chapter.title
                : chapterFull.title,
            body: body,
            cefrLevel: level.name,
            wordCount: UnicodeTokenizer.countWords(body),
            sourceId: chapterFull.sourceId,
            sourceName: chapterFull.sourceName,
            sourceUrl: chapterFull.sourceUrl,
            license: chapterFull.license,
            author: chapterFull.author,
          );
        }
      }
    } catch (_) {
      // Leave Chapter 1 downloadable inside CollectionDetailScreen.
    }

    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.collectionSavedSnackbar)),
    );
    _openDestination('/collection/$collectionId');
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final db = ref.read(appDatabaseProvider);
    final defaultLang = ref.read(appPreferencesProvider).targetLanguageCode;
    final packs = ref.read(languagePacksProvider).valueOrNull ?? const {};
    final lang = _resolveLanguageCode(defaultLang, packs);

    final sourceUrl = _urlController.text.trim();
    if (sourceUrl.isNotEmpty) {
      final existingId = await db.findTextIdBySourceUrl(
        languageCode: lang,
        sourceUrl: sourceUrl,
      );
      if (!mounted) return;
      if (existingId != null) {
        final l10n = AppLocalizations.of(context);
        setState(() => _saving = false);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.importDuplicateUrlError),
              action: SnackBarAction(
                label: l10n.discoverOpenInReader,
                onPressed: () {
                  if (mounted) {
                    _openDestination('/reader/$existingId');
                  }
                },
              ),
            ),
          );
        return;
      }
    }

    await _ensureOnboarded(lang);

    final body = _bodyController.text.trim();
    final resolvedLicense = _fetchedLicense ??
        (sourceUrl.isNotEmpty ? UrlImportService.personalStudyLicense : null);
    final id = await db.insertUserText(
      languageCode: lang,
      title: _titleController.text,
      body: body,
      cefrLevel: _selectedLevel.name,
      wordCount: UnicodeTokenizer.countWords(body),
      sourceName: _sourceController.text,
      sourceUrl: sourceUrl,
      author: _fetchedAuthor,
      license: resolvedLicense,
    );
    if (widget.initialCollectionId != null) {
      final existingCollection =
          await db.getCollectionById(widget.initialCollectionId!);
      if (existingCollection != null) {
        await db.addExistingTextToCollection(
          collectionId: widget.initialCollectionId!,
          textId: id,
        );
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).importSavedSuccess)),
    );
    _openDestination('/reader/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final capabilities = ref.watch(importPlatformCapabilitiesProvider);
    final helperButton = _buildPlatformHelperButton(context, l10n, capabilities);
    final defaultLang = ref.watch(
      appPreferencesProvider.select((s) => s.targetLanguageCode),
    );
    final packs = ref.watch(languagePacksProvider).valueOrNull ?? const {};
    final activeLang = _resolveLanguageCode(defaultLang, packs);
    final pack = packs[activeLang];
    final langName = pack?.nativeName ?? activeLang.toUpperCase();
    final languageOptions = packs.values.isNotEmpty
        ? packs.values
            .map((p) => (code: p.code, label: '${p.nativeName} (${p.code.toUpperCase()})'))
            .toList()
        : SupportedLanguages.targetLanguages
            .map((l) => (code: l.code, label: l.labelWithCode))
            .toList();

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/library');
            }
          },
        ),
        title: Text(l10n.importTitle),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.importFromUrlTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        ?helperButton,
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _fetchUrlController,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              hintText: l10n.importFromUrlHint,
                              isDense: true,
                              errorText: _urlFetchError,
                              errorMaxLines: 3,
                            ),
                            onSubmitted: (_) {
                              if (!_fetchingUrl) _fetchFromUrl();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(
                          onPressed: _fetchingUrl ? null : _fetchFromUrl,
                          child: _fetchingUrl
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.importFetchButton),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _fetchingUrl ? null : _pasteFromClipboard,
                        icon: const Icon(Icons.content_paste_go_rounded, size: 18),
                        label: Text(l10n.importPasteClipboardButton),
                      ),
                    ),
                    if (_showCorsHelp) ...[
                      const SizedBox(height: 10),
                      _buildCorsHelpActions(context, l10n, capabilities),
                    ],
                    if (_fetchedCollection != null) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saving ? null : _saveFetchedAsCollection,
                          icon: const Icon(Icons.collections_bookmark_outlined),
                          label: Text(
                            l10n.importAsCollectionButton(
                              _fetchedCollection!.chapters.length,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.importLegalDisclaimer,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.importLanguageField,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: languageOptions.map((option) {
                return ChoiceChip(
                  label: Text(option.label),
                  selected: option.code == activeLang,
                  onSelected: (_) {
                    setState(() {
                      _selectedLanguageCode = option.code;
                      _manualLanguageOverride = true;
                    });
                    _updateEstimatedLevel();
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: l10n.importTitleField),
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? l10n.importTitleRequired : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bodyController,
              decoration: InputDecoration(
                labelText: l10n.importBodyField,
                hintText: l10n.importBodyHint(langName),
                alignLabelWithHint: true,
              ),
              minLines: 7,
              maxLines: 14,
              onChanged: (_) => _updateEstimatedLevel(),
              validator: (v) =>
                  (v == null || v.trim().length < 40) ? l10n.importBodyTooShort : null,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.importEstimatedLevel,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CefrLevel.values.map((lvl) {
                return ChoiceChip(
                  label: Text(lvl.label),
                  selected: _selectedLevel == lvl,
                  onSelected: (_) {
                    setState(() {
                      _selectedLevel = lvl;
                      _manualOverride = true;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sourceController,
              decoration: InputDecoration(labelText: l10n.importSourceField),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _urlController,
              decoration: InputDecoration(labelText: l10n.importUrlField),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(l10n.importSaveButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
