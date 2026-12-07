import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.g.dart';

/// A surface that groups related content, such as one logged set. Pass
/// [onTap] to make the whole card a button.
class SpotterCard extends StatelessWidget {
  const SpotterCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const padded = EdgeInsets.all(SpotterSpace.lg);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padded, child: child)
          : ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: SpotterSize.tapTarget,
                minWidth: SpotterSize.tapTarget,
              ),
              child: InkWell(
                onTap: onTap,
                enableFeedback: false,
                borderRadius: BorderRadius.circular(SpotterRadius.lg),
                overlayColor: SpotterTheme.stateLayer(
                  Theme.of(context).colorScheme.onSurface,
                ),
                child: Padding(padding: padded, child: child),
              ),
            ),
    );
  }
}

/// A heading that starts a group of content on a screen.
class SpotterSectionHeader extends StatelessWidget {
  const SpotterSectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(
          top: SpotterSpace.md,
          bottom: SpotterSpace.sm,
        ),
        child: Text(
          title,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
