import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.g.dart';

/// The session total on Today, with Voltage's diagonal marks kept away from
/// the count and its label.
class SpotterTodayHero extends StatelessWidget {
  const SpotterTodayHero({super.key, required this.setCount});

  final int setCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;
    final shape = BorderRadius.circular(SpotterRadius.lg);
    return ClipRRect(
      borderRadius: shape,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: shape,
          border: scheme.brightness == Brightness.light
              ? Border.all(color: scheme.primary, width: SpotterSize.borderThin)
              : null,
        ),
        position: DecorationPosition.foreground,
        child: ColoredBox(
          color: scheme.primaryContainer,
          child: Stack(
            children: [
              PositionedDirectional(
                end: SpotterSize.borderThin,
                top: SpotterSize.borderThin,
                bottom: SpotterSize.borderThin,
                width: SpotterSize.heroMarkWidth,
                child: _Stripes(color: foreground),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SpotterSize.heroMinHeight,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    SpotterSpace.gutter,
                    SpotterSpace.sm,
                    SpotterSize.heroMarkWidth + SpotterSpace.sm,
                    SpotterSpace.sm,
                  ),
                  child: Semantics(
                    label: '$setCount ${setCount == 1 ? 'set' : 'sets'} logged',
                    excludeSemantics: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$setCount',
                          style: SpotterType.numericHero.copyWith(
                            color: foreground,
                          ),
                        ),
                        Text(
                          setCount == 1 ? 'Set logged' : 'Sets logged',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One action repeats the complete set. The caller supplies the last set and
/// handles the repeat when pressed.
class SpotterRepeatLastSet extends StatelessWidget {
  const SpotterRepeatLastSet({
    super.key,
    required this.exercise,
    required this.load,
    required this.unit,
    required this.reps,
    required this.onPressed,
  });

  final String exercise;
  final String load;
  final String unit;
  final int reps;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          foregroundColor: scheme.onSurface,
          backgroundColor: scheme.surfaceContainerHigh,
          minimumSize: const Size(
            SpotterSize.tapTarget,
            SpotterSize.buttonHeight,
          ),
        ).copyWith(overlayColor: SpotterTheme.stateLayer(scheme.onSurface)),
        child: Row(
          children: [
            Icon(Icons.replay, color: scheme.primary),
            const SizedBox(width: SpotterSpace.sm),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$exercise '),
                    TextSpan(text: load, style: SpotterType.numericTile),
                    TextSpan(text: '\u00a0$unit ×\u00a0'),
                    TextSpan(text: '$reps', style: SpotterType.numericTile),
                    const TextSpan(text: ' again'),
                  ],
                ),
                semanticsLabel: 'Repeat $exercise, $load $unit, $reps reps',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A record and its gain, marked with the same diagonal detail as Today.
class SpotterPersonalRecordCard extends StatelessWidget {
  const SpotterPersonalRecordCard({
    super.key,
    required this.exercise,
    required this.load,
    required this.unit,
    required this.reps,
    this.gain,
  });

  final String exercise;
  final String load;
  final String unit;
  final int reps;
  final String? gain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onSecondaryContainer;
    return ClipRRect(
      borderRadius: BorderRadius.circular(SpotterRadius.lg),
      child: ColoredBox(
        color: scheme.secondaryContainer,
        child: Stack(
          children: [
            PositionedDirectional(
              end: SpotterSpace.none,
              top: SpotterSpace.none,
              bottom: SpotterSpace.none,
              width: SpotterSize.recordMarkWidth,
              child: _Stripes(color: foreground),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                SpotterSpace.lg,
                SpotterSpace.lg,
                SpotterSize.recordMarkWidth + SpotterSpace.sm,
                SpotterSpace.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Personal record',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ),
                  const SizedBox(height: SpotterSpace.xs),
                  Text(
                    exercise,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: foreground,
                    ),
                  ),
                  const SizedBox(height: SpotterSpace.xs),
                  Wrap(
                    spacing: SpotterSpace.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: load,
                              style: SpotterType.numericLarge,
                            ),
                            TextSpan(
                              text: ' $unit × $reps',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: foreground,
                          ),
                        ),
                        semanticsLabel: '$load $unit, $reps reps',
                      ),
                      if (gain != null)
                        Text(
                          gain!,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: foreground,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stripes extends StatelessWidget {
  const _Stripes({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _StripePainter(color.withValues(alpha: SpotterOpacity.decoration)),
  );
}

class _StripePainter extends CustomPainter {
  const _StripePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = SpotterSize.stripeWidth;
    canvas.clipRect(Offset.zero & size);
    for (
      var x = 0.0;
      x < size.width + SpotterSize.stripeSlope;
      x += SpotterSize.stripePitch
    ) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x - SpotterSize.stripeSlope, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) => color != oldDelegate.color;
}
