import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/models/exercise_model.dart';
import '../../../domain/nlp/unicode_tokenizer.dart';

/// Displays reading text where every word token is individually clickable
/// while optionally highlighting study words (e.g., articles or prepositions).
class InteractiveReaderText extends StatefulWidget {
  const InteractiveReaderText({
    super.key,
    required this.body,
    required this.baseStyle,
    required this.onWordTap,
    this.highlightedWords = const {},
    this.highlightColor,
  });

  final String body;
  final TextStyle baseStyle;
  final ValueChanged<String> onWordTap;
  final Set<String> highlightedWords;
  final Color? highlightColor;

  @override
  State<InteractiveReaderText> createState() => _InteractiveReaderTextState();
}

class _InteractiveReaderTextState extends State<InteractiveReaderText> {
  late List<TextToken> _tokens;
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _rebuildTokensAndRecognizers();
  }

  @override
  void didUpdateWidget(covariant InteractiveReaderText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.body != widget.body) {
      _disposeRecognizers();
      _rebuildTokensAndRecognizers();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  void _rebuildTokensAndRecognizers() {
    _tokens = UnicodeTokenizer.tokenize(widget.body);
    for (final token in _tokens) {
      if (!token.isWord) continue;
      final word = token.text;
      final recognizer = TapGestureRecognizer()
        ..onTap = () => widget.onWordTap(word);
      _recognizers.add(recognizer);
    }
  }

  @override
  Widget build(BuildContext context) {
    var recognizerIndex = 0;
    final spans = <InlineSpan>[];

    for (final token in _tokens) {
      if (!token.isWord) {
        spans.add(TextSpan(text: token.text));
        continue;
      }

      final recognizer = _recognizers[recognizerIndex++];
      final isHighlighted = widget.highlightColor != null &&
          widget.highlightedWords.contains(token.text.toLowerCase());

      spans.add(
        TextSpan(
          text: token.text,
          recognizer: recognizer,
          mouseCursor: SystemMouseCursors.click,
          style: isHighlighted
              ? TextStyle(
                  backgroundColor: widget.highlightColor,
                  fontWeight: FontWeight.w600,
                )
              : null,
        ),
      );
    }

    return Text.rich(
      TextSpan(
        style: widget.baseStyle,
        children: spans,
      ),
    );
  }
}
