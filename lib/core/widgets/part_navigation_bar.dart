import 'package:material_ui/material_ui.dart';

class PartNavigationBar extends StatelessWidget {
  const PartNavigationBar({
    super.key,
    required this.currentPartIndex,
    required this.totalParts,
    required this.label,
    required this.onSelectPart,
  });

  final int currentPartIndex;
  final int totalParts;
  final String label;
  final ValueChanged<int> onSelectPart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_left),
              onPressed: currentPartIndex > 0
                  ? () => onSelectPart(currentPartIndex - 1)
                  : null,
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.chevron_right),
              onPressed: currentPartIndex + 1 < totalParts
                  ? () => onSelectPart(currentPartIndex + 1)
                  : null,
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(totalParts, (idx) {
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text('${idx + 1}'),
                  selected: idx == currentPartIndex,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => onSelectPart(idx),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
