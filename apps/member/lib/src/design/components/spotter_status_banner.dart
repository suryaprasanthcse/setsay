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
    final (background, foreground, icon, iconLabel) = switch (status) {
      SpotterStatus.info => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.info_outline,
        'Information',
      ),
      SpotterStatus.success => (
        statusColors.successContainer,
        statusColors.onSuccessContainer,
        Icons.check_circle_outline,
        'Done',
      ),
      SpotterStatus.warning => (
        statusColors.warningContainer,
        statusColors.onWarningContainer,
        Icons.warning_amber_outlined,
        'Warning',
      ),
      SpotterStatus.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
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
          borderRadius: BorderRadius.circular(SpotterRadius.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SpotterSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: foreground,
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
                    if (actionLabel != null)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: onAction,
                          style: TextButton.styleFrom(
                            foregroundColor: foreground,
                          ),
                          child: Text(actionLabel!),
                        ),
                      ),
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
