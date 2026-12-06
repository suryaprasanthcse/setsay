import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.g.dart';

/// The kind of message a [SpotterStatusBanner] carries. Each has its own
/// icon as well as its own colour, so the meaning never rests on colour
/// alone.
enum SpotterStatus { info, success, warning, error }

/// A message about the app's state, such as offline, sets waiting to sync or
/// an upgrade being required, with an optional action.
class SpotterStatusBanner extends StatelessWidget {
  const SpotterStatusBanner({
    super.key,
    required this.status,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'Give both actionLabel and onAction, or neither.',
       );

  final SpotterStatus status;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColors = context.statusColors;
    final (background, foreground, accent, icon, iconLabel) = switch (status) {
      SpotterStatus.info => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        scheme.onSecondaryContainer,
        Icons.info_outline,
        'Information',
      ),
      SpotterStatus.success => (
        statusColors.successContainer,
        statusColors.onSuccessContainer,
        statusColors.onSuccessContainer,
        Icons.check_circle_outline,
        'Done',
      ),
      SpotterStatus.warning => (
        statusColors.warningContainer,
        statusColors.onWarningContainer,
        statusColors.warning,
        Icons.warning_amber_outlined,
        'Warning',
      ),
      SpotterStatus.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        scheme.error,
        Icons.error_outline,
        'Problem',
      ),
    };

    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: accent, width: SpotterSize.borderThin),
          borderRadius: BorderRadius.circular(SpotterRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SpotterSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: accent,
                size: SpotterSize.icon,
                semanticLabel: iconLabel,
              ),
              const SizedBox(width: SpotterSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: foreground,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: SpotterSpace.xxs),
                      Text(
                        message!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ],
                    if (actionLabel != null) ...[
                      const SizedBox(height: SpotterSpace.xs),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: onAction,
                          style: ButtonStyle(
                            foregroundColor: WidgetStatePropertyAll(foreground),
                            overlayColor: SpotterTheme.stateLayer(foreground),
                            visualDensity: VisualDensity.standard,
                            padding: const WidgetStatePropertyAll(
                              EdgeInsets.symmetric(horizontal: SpotterSpace.sm),
                            ),
                          ),
                          child: Text(actionLabel!),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
