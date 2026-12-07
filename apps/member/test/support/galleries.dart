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
    padding: const EdgeInsets.all(SpotterSpace.gutter),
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
        icon: Icons.fitness_center,
        title: 'No sets yet today',
        message: 'Log a set to start tracking today’s workout.',
        actionLabel: 'Log set',
        onAction: _noop,
      ),
    ]),
  ),
  Gallery('today', () => const _TodayExample()),
  Gallery('manual_entry', () => const _ManualEntryExample()),
  Gallery(
    'voice_review',
    () => _screen('Review set', [
      SpotterConfirmCard(
        exercise: 'Bench press',
        loadReview: const SpotterLoadReview(
          grams: 1120000,
          maximumGrams: 500000,
          previousGrams: 80000,
        ),
        enableSaveHaptics: false,
        onSave: () async => false,
        onEdit: _noop,
        onRerecord: _noop,
        onDiscard: _noop,
        fields: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SpotterField(
              label: 'Sets',
              value: '1',
              aiFilled: true,
              onTap: _noop,
            ),
            _gap,
            SpotterField(label: 'Reps', value: '8', onTap: _noop),
            _gap,
            SpotterField(
              label: 'Load',
              value: '1120',
              unit: 'kg',
              confidence: SpotterConfidence.low,
              onTap: _noop,
            ),
          ],
        ),
      ),
    ]),
  ),
  Gallery(
    'records',
    () => _screen('Records', const [
      SpotterPersonalRecordCard(
        exercise: 'Barbell squat',
        load: '105',
        unit: 'kg',
        reps: 5,
        gain: '+5 kg',
      ),
    ]),
  ),
];

class _TodayExample extends StatefulWidget {
  const _TodayExample();

  @override
  State<_TodayExample> createState() => _TodayExampleState();
}

class _TodayExampleState extends State<_TodayExample> {
  var _setCount = 3;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _screen('Setsay', [
      Text('Mon, 7 Dec', style: text.labelMedium),
      Text('Today', style: text.displayLarge),
      _gap,
      SpotterTodayHero(setCount: _setCount),
      _gap,
      const Row(
        children: [
          Expanded(
            child: SpotterButton(
              label: 'Log set',
              icon: Icons.add,
              onPressed: _noop,
            ),
          ),
          SizedBox(width: SpotterSpace.sm),
          SpotterButton(
            label: 'Voice',
            icon: Icons.mic_none,
            variant: SpotterButtonVariant.secondary,
            onPressed: _noop,
            expand: false,
          ),
        ],
      ),
      const SpotterSectionHeader('Recent sets'),
      SpotterRepeatLastSet(
        exercise: 'Bench press',
        load: '80',
        unit: 'kg',
        reps: 8,
        onPressed: () => setState(() => _setCount++),
      ),
      _gap,
      const SpotterCard(child: Text('Bench press · 75 kg × 10')),
    ]);
  }
}

class _ManualEntryExample extends StatefulWidget {
  const _ManualEntryExample();

  @override
  State<_ManualEntryExample> createState() => _ManualEntryExampleState();
}

class _ManualEntryExampleState extends State<_ManualEntryExample> {
  static const labels = ['Sets', 'Reps', 'Load'];
  final _values = ['1', '8', '82.5'];
  var _selected = 2;
  var _replaceValue = true;

  String get _active => _values[_selected];

  void _update(String value) {
    setState(() {
      _values[_selected] = value;
      _replaceValue = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final values = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Exercise', style: text.labelMedium),
        Text('Bench press', style: text.headlineLarge),
        _gap,
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < labels.length; index++) ...[
                if (index != 0) const SizedBox(width: SpotterSpace.sm),
                Expanded(
                  flex: index == 2 ? 6 : 4,
                  child: SpotterValueTile(
                    label: labels[index],
                    value: _values[index].isEmpty ? '–' : _values[index],
                    unit: index == 2 ? 'kg' : null,
                    selected: _selected == index,
                    onPressed: () => setState(() {
                      _selected = index;
                      _replaceValue = true;
                    }),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    final keypad = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SpotterNumericKeypad(
          onDigit: (digit) {
            if (_replaceValue) {
              _update('$digit');
            } else if (_active.length < 5) {
              _update('$_active$digit');
            }
          },
          onDecimal: _selected == 2 && (_replaceValue || !_active.contains('.'))
              ? () => _update(
                  _replaceValue || _active.isEmpty ? '0.' : '$_active.',
                )
              : null,
          onBackspace: _active.isEmpty
              ? null
              : () => _update(_active.substring(0, _active.length - 1)),
        ),
        _gap,
        SpotterButton(
          label: 'Save set',
          onPressed: _values.every((value) => num.tryParse(value) != null)
              ? _noop
              : null,
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Manual entry')),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(SpotterSpace.gutter),
            sliver: SliverToBoxAdapter(child: values),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: SpotterSpace.gutter,
            ),
            sliver: SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: SpotterSpace.gutter),
                child: keypad,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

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
