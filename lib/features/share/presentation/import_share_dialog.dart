import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/share_payload.dart';

Future<void> showImportShareDialog(BuildContext context) async {
  final result = await showDialog<ShareReference>(
    context: context,
    builder: (_) => const _ImportShareDialog(),
  );

  if (!context.mounted || result == null) return;
  switch (result.kind) {
    case ShareReferenceKind.exerciseData:
      context.push(
        '/share?d=${Uri.encodeQueryComponent(result.value)}',
      );
    case ShareReferenceKind.gistId:
      context.push(
        '/share?gist=${Uri.encodeQueryComponent(result.value)}',
      );
    case ShareReferenceKind.rawJson:
      context.push('/share', extra: result.value);
  }
}

class _ImportShareDialog extends StatefulWidget {
  const _ImportShareDialog();

  @override
  State<_ImportShareDialog> createState() => _ImportShareDialogState();
}

class _ImportShareDialogState extends State<_ImportShareDialog> {
  final _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final ref = ShareCodec.parseShareInput(_controller.text);
    if (ref == null) {
      setState(() => _errorText = l10n.shareImportInvalid);
      return;
    }
    Navigator.pop(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.shareImportTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              maxLines: 3,
              minLines: 1,
              decoration: InputDecoration(
                hintText: l10n.shareImportInputHint,
                errorText: _errorText,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => _submit(l10n),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => _submit(l10n),
          child: Text(l10n.shareImportContinue),
        ),
      ],
    );
  }
}
