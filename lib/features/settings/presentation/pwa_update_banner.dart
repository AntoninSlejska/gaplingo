import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../data/web_update_service.dart';

/// Top-of-shell banner prompting Web PWA users to reload into a new release.
class PwaUpdateBanner extends ConsumerWidget {
  const PwaUpdateBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateState = ref.watch(
      webUpdateControllerProvider.select(
        (s) => (show: s.showBanner, isApplying: s.isApplying),
      ),
    );
    if (!updateState.show) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.primaryContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                Icons.system_update_outlined,
                size: 20,
                color: colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.pwaUpdateAvailableBanner,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: updateState.isApplying
                    ? null
                    : () => ref
                        .read(webUpdateControllerProvider.notifier)
                        .applyUpdate(),
                child: Text(l10n.pwaUpdateNow),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                color: colorScheme.onPrimaryContainer,
                tooltip: l10n.pwaUpdateDismiss,
                onPressed: updateState.isApplying
                    ? null
                    : () => ref
                        .read(webUpdateControllerProvider.notifier)
                        .dismissBanner(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
