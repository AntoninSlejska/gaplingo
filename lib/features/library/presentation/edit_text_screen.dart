import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_providers.dart';
import '../../../domain/models/language_pack.dart';
import '../../../domain/nlp/readability_estimator.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';
import '../../../l10n/app_localizations.dart';

class EditTextScreen extends ConsumerStatefulWidget {
  const EditTextScreen({super.key, required this.textId});

  final int textId;

  @override
  ConsumerState<EditTextScreen> createState() => _EditTextScreenState();
}

class _EditTextScreenState extends ConsumerState<EditTextScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _sourceController = TextEditingController();
  final _urlController = TextEditingController();

  TextEntry? _entry;
  CefrLevel _selectedLevel = CefrLevel.b1;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadText);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _sourceController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _loadText() async {
    final entry = await ref.read(appDatabaseProvider).getTextById(widget.textId);
    if (!mounted) return;
    if (entry != null) {
      _titleController.text = entry.title;
      _bodyController.text = entry.body;
      _sourceController.text = entry.sourceName;
      _urlController.text = entry.sourceUrl ?? '';
      _selectedLevel = CefrLevel.fromCode(entry.cefrLevel);
    }
    setState(() {
      _entry = entry;
      _loading = false;
    });
  }

  void _autoEstimateLevel() {
    final entry = _entry;
    if (entry == null) return;
    final packs = ref.read(languagePacksProvider).valueOrNull;
    final pack = packs?[entry.languageCode];
    final estimated = ReadabilityEstimator.estimateCefr(
      _bodyController.text,
      metric: pack?.readabilityMetric ?? 'lix',
      abbreviations: pack?.abbreviations ?? const [],
    );
    setState(() => _selectedLevel = estimated);
  }

  Future<void> _save() async {
    final entry = _entry;
    if (entry == null || !_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final db = ref.read(appDatabaseProvider);
    final l10n = AppLocalizations.of(context);
    final candidateUrl = _urlController.text.trim();

    if (candidateUrl.isNotEmpty) {
      final hasConflict = await db.hasConflictingSourceUrl(
        excludeTextId: entry.id,
        languageCode: entry.languageCode,
        sourceUrl: candidateUrl,
      );
      if (!mounted) return;
      if (hasConflict) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.editTextDuplicateUrl)),
        );
        return;
      }
    }

    final body = _bodyController.text.trim();
    await db.updateTextEntry(
      textId: entry.id,
      title: _titleController.text,
      body: body,
      cefrLevel: _selectedLevel.name,
      wordCount: UnicodeTokenizer.countWords(body),
      sourceName: _sourceController.text,
      sourceUrl: _urlController.text,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.editTextSaved)),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_entry == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.editTextTitle)),
        body: const Center(child: Text('Text not found')),
      );
    }

    final words = UnicodeTokenizer.countWords(_bodyController.text);
    final paragraphs = UnicodeTokenizer.splitParagraphs(_bodyController.text).length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editTextTitle)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
                alignLabelWithHint: true,
              ),
              minLines: 8,
              maxLines: 16,
              onChanged: (_) => setState(() {}),
              validator: (v) =>
                  (v == null || v.trim().length < 40) ? l10n.importBodyTooShort : null,
            ),
            const SizedBox(height: 6),
            Text(
              '${l10n.libraryWordCount(words)} · $paragraphs paragraphs',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  l10n.importEstimatedLevel,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _autoEstimateLevel,
                  icon: const Icon(Icons.auto_fix_high_outlined, size: 18),
                  label: Text(l10n.editTextRecalculateLevel),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CefrLevel.values.map((lvl) {
                return ChoiceChip(
                  label: Text(lvl.label),
                  selected: _selectedLevel == lvl,
                  onSelected: (_) => setState(() => _selectedLevel = lvl),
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
                child: Text(l10n.editTextSaveButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
