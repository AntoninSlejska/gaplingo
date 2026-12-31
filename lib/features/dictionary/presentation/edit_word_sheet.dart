import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../core/widgets/overlay_toast.dart';
import '../../../l10n/app_localizations.dart';

/// Opens a modal bottom sheet for creating a manual word entry or editing an existing one.
Future<int?> showEditWordSheet(
  BuildContext context, {
  required String languageCode,
  DictionaryWord? existingWord,
  String? initialHeadword,
  int? sourceTextId,
  bool showOverlayFeedback = false,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => EditWordSheet(
      languageCode: languageCode,
      existingWord: existingWord,
      initialHeadword: initialHeadword,
      sourceTextId: sourceTextId,
      showOverlayFeedback: showOverlayFeedback,
    ),
  );
}

class EditWordSheet extends ConsumerStatefulWidget {
  const EditWordSheet({
    super.key,
    required this.languageCode,
    this.existingWord,
    this.initialHeadword,
    this.sourceTextId,
    this.showOverlayFeedback = false,
  });

  final String languageCode;
  final DictionaryWord? existingWord;
  final String? initialHeadword;
  final int? sourceTextId;
  final bool showOverlayFeedback;

  @override
  ConsumerState<EditWordSheet> createState() => _EditWordSheetState();
}

class _EditWordSheetState extends ConsumerState<EditWordSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _headwordController;
  late final TextEditingController _definitionController;
  late final TextEditingController _noteController;
  late final TextEditingController _posController;
  late final TextEditingController _ipaController;
  late final TextEditingController _exampleController;
  bool _saving = false;
  String? _duplicateError;

  bool get _isEditing => widget.existingWord != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingWord;
    _headwordController = TextEditingController(
      text: existing?.headword ?? widget.initialHeadword ?? '',
    );
    _definitionController = TextEditingController(
      text: existing?.primaryDefinition ?? '',
    );
    _noteController = TextEditingController(
      text: existing?.personalNote ?? '',
    );
    _posController = TextEditingController(
      text: existing?.partOfSpeech ?? '',
    );
    _ipaController = TextEditingController(
      text: existing?.ipa ?? '',
    );
    _exampleController = TextEditingController(
      text: existing?.contextSentence ?? '',
    );
  }

  @override
  void dispose() {
    _headwordController.dispose();
    _definitionController.dispose();
    _noteController.dispose();
    _posController.dispose();
    _ipaController.dispose();
    _exampleController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _duplicateError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final l10n = AppLocalizations.of(context);
    final db = ref.read(appDatabaseProvider);
    final headword = _headwordController.text.trim();
    final definition = _definitionController.text.trim();
    final note = _noteController.text.trim();
    final pos = _posController.text.trim();
    final ipa = _ipaController.text.trim();
    final example = _exampleController.text.trim();

    setState(() => _saving = true);
    try {
      final int savedId;
      final excludeId = _isEditing ? widget.existingWord!.id : -1;
      final targetLang =
          _isEditing ? widget.existingWord!.languageCode : widget.languageCode;
      final conflict = await db.hasConflictingDictionaryWord(
        excludeWordId: excludeId,
        languageCode: targetLang,
        normalizedWord: headword,
      );
      if (conflict) {
        if (mounted) {
          setState(() {
            _saving = false;
            _duplicateError = l10n.dictionaryDuplicateWordError;
          });
        }
        return;
      }

      if (_isEditing) {
        final existing = widget.existingWord!;
        await db.updateDictionaryWordDetails(
          wordId: existing.id,
          headword: headword,
          primaryDefinition: definition,
          partOfSpeech: pos.isEmpty ? null : pos,
          ipa: ipa.isEmpty ? null : ipa,
          personalNote: note.isEmpty ? null : note,
          contextSentence: example.isEmpty ? null : example,
        );
        savedId = existing.id;
      } else {
        savedId = await db.upsertManualDictionaryWord(
          languageCode: widget.languageCode,
          headword: headword,
          primaryDefinition: definition,
          partOfSpeech: pos.isEmpty ? null : pos,
          ipa: ipa.isEmpty ? null : ipa,
          personalNote: note.isEmpty ? null : note,
          contextSentence: example.isEmpty ? null : example,
          sourceTextId: widget.sourceTextId,
        );
      }

      if (!mounted) return;
      final message = _isEditing
          ? l10n.dictionaryWordUpdatedSnackbar
          : l10n.dictionaryWordAddedSnackbar;
      if (widget.showOverlayFeedback) {
        showOverlayToast(context, message: message);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
      Navigator.of(context).pop(savedId);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing
                            ? l10n.dictionaryFormEditTitle
                            : l10n.dictionaryFormAddTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    Chip(
                      label: Text(widget.languageCode.toUpperCase()),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _headwordController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.dictionaryFormWordLabel,
                    errorText: _duplicateError,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.dictionaryFormWordRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _definitionController,
                  minLines: 2,
                  maxLines: 4,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.dictionaryFormDefinitionLabel,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.dictionaryFormDefinitionRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteController,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: l10n.dictionaryFormNoteLabel,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _posController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.dictionaryFormPosLabel,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _ipaController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.dictionaryFormIpaLabel,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _exampleController,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: l10n.dictionaryFormExampleLabel,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed:
                          _saving ? null : () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
