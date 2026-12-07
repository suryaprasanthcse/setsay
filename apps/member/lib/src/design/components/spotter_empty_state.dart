import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';
import 'spotter_button.dart';
import 'spotter_card.dart';

/// What a screen shows when it has nothing yet, with an optional way
/// forward.
class SpotterEmptyState extends StatelessWidget {
  const SpotterEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'Give both actionLabel and onAction, or neither.',
       );

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SpotterCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: SpotterSpace.sm),
          DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(SpotterRadius.lg),
            ),
            child: SizedBox.square(
              dimension: SpotterSize.iconTile,
              child: Icon(
                icon,
                size: SpotterSize.iconLarge,
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
          const SizedBox(height: SpotterSpace.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: SpotterSpace.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: SpotterSpace.xl),
            SpotterButton(
              label: actionLabel!,
              onPressed: onAction,
              variant: SpotterButtonVariant.secondary,
              expand: false,
            ),
          ],
        ],
      ),
    );
  }
}
