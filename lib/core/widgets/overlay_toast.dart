import 'dart:async';

import 'package:material_ui/material_ui.dart';

class _ActiveOverlayToast {
  _ActiveOverlayToast({required this.id, required this.entry});

  final int id;
  final OverlayEntry entry;
  bool removed = false;

  void remove() {
    if (removed) return;
    removed = true;
    entry
      ..remove()
      ..dispose();
  }
}

_ActiveOverlayToast? _activeToast;
int _nextToastId = 0;

/// Dismisses any currently visible overlay toast immediately.
void hideOverlayToast() {
  final current = _activeToast;
  if (current == null) return;
  _activeToast = null;
  current.remove();
}

/// Shows a transient notification above active modal routes and bottom sheets.
///
/// Replaces any existing overlay toast and dismisses automatically after
/// [duration], even when [actionLabel] is provided. Falls back to
/// [ScaffoldMessenger] when no [Overlay] ancestor is available.
void showOverlayToast(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 4),
}) {
  hideOverlayToast();

  final overlay =
      Overlay.maybeOf(context, rootOverlay: true) ?? Overlay.maybeOf(context);
  if (overlay == null) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: duration,
          persist: false,
          action: (actionLabel != null && onAction != null)
              ? SnackBarAction(label: actionLabel, onPressed: onAction)
              : null,
        ),
      );
    return;
  }

  final toastId = ++_nextToastId;
  late final _ActiveOverlayToast handle;
  final entry = OverlayEntry(
    builder: (overlayContext) => _OverlayToastBanner(
      toastId: toastId,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
      onDismissed: () {
        handle.remove();
        if (identical(_activeToast, handle)) {
          _activeToast = null;
        }
      },
      onDisposed: () {
        if (identical(_activeToast, handle)) {
          _activeToast = null;
        }
      },
    ),
  );

  handle = _ActiveOverlayToast(id: toastId, entry: entry);
  _activeToast = handle;
  overlay.insert(entry);
}

class _OverlayToastBanner extends StatefulWidget {
  const _OverlayToastBanner({
    required this.toastId,
    required this.message,
    this.actionLabel,
    this.onAction,
    required this.duration,
    required this.onDismissed,
    required this.onDisposed,
  });

  final int toastId;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Duration duration;
  final VoidCallback onDismissed;
  final VoidCallback onDisposed;

  @override
  State<_OverlayToastBanner> createState() => _OverlayToastBannerState();
}

class _OverlayToastBannerState extends State<_OverlayToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    reverseDuration: const Duration(milliseconds: 180),
  );
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -0.35),
    end: Offset.zero,
  ).animate(_fade);

  Timer? _dismissTimer;
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_controller.forward());
    _dismissTimer = Timer(widget.duration, _dismiss);
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _fade.dispose();
    _controller.dispose();
    widget.onDisposed();
    super.dispose();
  }

  void _dismiss() {
    if (_dismissing) return;
    _dismissing = true;
    _dismissTimer?.cancel();
    _dismissTimer = null;
    unawaited(
      _controller.reverse().whenComplete(() {
        if (mounted) {
          widget.onDismissed();
        }
      }),
    );
  }

  void _handleAction() {
    if (_dismissing) return;
    _dismissing = true;
    _dismissTimer?.cancel();
    _dismissTimer = null;
    widget.onAction?.call();
    if (!mounted) return;
    unawaited(
      _controller.reverse().whenComplete(() {
        if (mounted) {
          widget.onDismissed();
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snackBarTheme = theme.snackBarTheme;
    final backgroundColor =
        snackBarTheme.backgroundColor ?? theme.colorScheme.inverseSurface;
    final foregroundColor = snackBarTheme.contentTextStyle?.color ??
        theme.colorScheme.onInverseSurface;
    final actionColor =
        snackBarTheme.actionTextColor ?? theme.colorScheme.inversePrimary;
    final topInset = MediaQuery.paddingOf(context).top;
    final hasAction = widget.actionLabel != null && widget.onAction != null;

    return Positioned(
      top: topInset + 12,
      left: 16,
      right: 16,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SlideTransition(
            position: _slide,
            child: FadeTransition(
              opacity: _fade,
              child: Dismissible(
                key: ValueKey<int>(widget.toastId),
                direction: DismissDirection.up,
                onDismissed: (_) {
                  _dismissing = true;
                  _dismissTimer?.cancel();
                  _dismissTimer = null;
                  widget.onDismissed();
                },
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  child: Material(
                    color: backgroundColor,
                    elevation: 6,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        hasAction ? 4 : 12,
                        hasAction ? 8 : 16,
                        hasAction ? 4 : 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.message,
                              style: (snackBarTheme.contentTextStyle ??
                                      theme.textTheme.bodyMedium)
                                  ?.copyWith(color: foregroundColor),
                            ),
                          ),
                          if (hasAction) ...[
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: _handleAction,
                              style: TextButton.styleFrom(
                                foregroundColor: actionColor,
                                visualDensity: VisualDensity.compact,
                              ),
                              child: Text(widget.actionLabel!),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
