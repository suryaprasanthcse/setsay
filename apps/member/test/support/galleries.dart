import 'package:material_ui/material_ui.dart';
import 'package:spotter_member/src/design/design.dart';

/// A screen that shows one group of base components in its states, for the
/// golden and accessibility tests.
class Gallery {
  const Gallery(this.name, this.build);

  /// File-safe name, used in golden paths.
  final String name;
  final Widget Function() build;
}

void _noop() {}

Widget _screen(String title, List<Widget> children) => Scaffold(
  appBar: AppBar(title: Text(title)),
  body: ListView(
    padding: const EdgeInsets.all(SpotterSpace.lg),
    children: children,
  ),
);

const Widget _gap = SizedBox(height: SpotterSpace.md);

final List<Gallery> galleries = [
  Gallery(
    'buttons',
    () => _screen('Buttons', [
      const SpotterButton(
        label: 'Save set',
        icon: Icons.check,
        onPressed: _noop,
      ),
      _gap,
      const SpotterButton(
        label: 'Re-record',
        icon: Icons.mic_none,
        variant: SpotterButtonVariant.secondary,
        onPressed: _noop,
      ),
      _gap,
      const SpotterButton(
        label: 'Discard',
        icon: Icons.delete_outline,
        variant: SpotterButtonVariant.destructive,
        onPressed: _noop,
      ),
      _gap,
      const SpotterButton(
        label: 'Save set',
        icon: Icons.check,
        onPressed: null,
      ),
      const SpotterSectionHeader('Saved set'),
      const Wrap(
        spacing: SpotterSpace.sm,
        runSpacing: SpotterSpace.sm,
        children: [
          SpotterButton(
            label: 'Undo',
            variant: SpotterButtonVariant.quiet,
            expand: false,
            onPressed: _noop,
          ),
          SpotterButton(
            label: 'Edit',
            variant: SpotterButtonVariant.secondary,
            expand: false,
            onPressed: _noop,
          ),
        ],
      ),
    ]),
  ),
  Gallery('fields', () => _screen('Confirm set', [const _ConfirmSetExample()])),
  Gallery(
    'banners',
    () => _screen('Status', const [
      SpotterStatusBanner(
        status: SpotterStatus.info,
        title: 'Offline',
        message: 'Sets stay on this phone and sync when you are online.',
      ),
      _gap,
      SpotterStatusBanner(
        status: SpotterStatus.warning,
        title: '3 sets waiting to sync',
        message: 'Saved on your phone.',
        actionLabel: 'Sync now',
        onAction: _noop,
      ),
      _gap,
      SpotterStatusBanner(
        status: SpotterStatus.success,
        title: 'All sets synced',
      ),
      _gap,
      SpotterStatusBanner(
        status: SpotterStatus.error,
        title: 'Update required',
        message: 'Sync is paused.',
        actionLabel: 'Update',
        onAction: _noop,
      ),
    ]),
  ),
  Gallery(
    'empty_state',
    () => _screen('Today', const [
      SpotterEmptyState(
        icon: Icons.mic_none,
        title: 'No sets yet today',
        message:
            'Tap the microphone and say a set, like "squat 3 by 8 at 100".',
        actionLabel: 'Type a set instead',
        onAction: _noop,
      ),
    ]),
  ),
];

class _ConfirmSetExample extends StatefulWidget {
  const _ConfirmSetExample();

  @override
  State<_ConfirmSetExample> createState() => _ConfirmSetExampleState();
}

class _ConfirmSetExampleState extends State<_ConfirmSetExample> {
  var _sets = 3;

  @override
  Widget build(BuildContext context) {
    return SpotterConfirmCard(
      exercise: 'Barbell back squat',
      enableSaveHaptics: false,
      onSave: () async => false,
      onEdit: _noop,
      onRerecord: _noop,
      onDiscard: _noop,
      fields: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final numberSize = SpotterType.numericMedium.fontSize!;
              final scale =
                  MediaQuery.textScalerOf(context).scale(numberSize) /
                  numberSize;
              final metricWidth = SpotterSize.metricTileMinWidth * scale;
              final sideBySide =
                  constraints.maxWidth >= metricWidth * 2 + SpotterSpace.sm;
              final tileWidth = sideBySide
                  ? (constraints.maxWidth - SpotterSpace.sm) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: SpotterSpace.sm,
                runSpacing: SpotterSpace.sm,
                children: [
                  SizedBox(
                    width: tileWidth,
                    child: SpotterField(
                      label: 'Sets × reps',
                      value: '$_sets × 8',
                      onTap: _noop,
                    ),
                  ),
                  SizedBox(
                    width: tileWidth,
                    child: const SpotterField(
                      label: 'Load',
                      value: '100',
                      unit: 'kg',
                      confidence: SpotterConfidence.low,
                      onTap: _noop,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: SpotterSpace.sm),
          const SpotterField(
            label: 'Effort',
            value: 'RPE 8',
            aiFilled: true,
            onTap: _noop,
          ),
          const SizedBox(height: SpotterSpace.md),
          SpotterCountStepper(
            label: 'Sets',
            value: _sets,
            min: 1,
            onChanged: (value) => setState(() => _sets = value),
          ),
        ],
      ),
    );
  }
}
