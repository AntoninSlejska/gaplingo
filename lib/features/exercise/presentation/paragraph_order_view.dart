import 'package:material_ui/material_ui.dart';

import '../../../domain/models/exercise_model.dart';
import '../../../domain/models/exercise_progress.dart';
import '../../../l10n/app_localizations.dart';
import 'exercise_runner_screen.dart';
import 'sequence_order_view.dart';

class ParagraphOrderView extends StatelessWidget {
  const ParagraphOrderView({
    super.key,
    required this.exercise,
    required this.fontScale,
    required this.onWordTap,
    required this.onProgressChanged,
    required this.onComplete,
    this.initialProgress,
    this.onProgressSnapshotChanged,
  });

  final ParagraphOrderExercise exercise;
  final double fontScale;
  final ValueChanged<String> onWordTap;
  final ValueChanged<int> onProgressChanged;
  final ValueChanged<ExerciseSubmission> onComplete;
  final SequenceOrderProgressSnapshot? initialProgress;
  final ValueChanged<SequenceOrderProgressSnapshot>? onProgressSnapshotChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SequenceOrderView(
      items: exercise.originalParagraphs,
      shuffledOrder: exercise.shuffledOrder,
      itemKeyPrefix: 'para',
      instructionText: l10n.exerciseParagraphInstruction,
      perfectText: l10n.exerciseParagraphPerfect,
      wrongCountBuilder: l10n.exerciseParagraphWrongCount,
      fontScale: fontScale,
      onWordTap: onWordTap,
      onProgressChanged: onProgressChanged,
      onComplete: onComplete,
      initialProgress: initialProgress,
      onProgressSnapshotChanged: onProgressSnapshotChanged,
    );
  }
}
