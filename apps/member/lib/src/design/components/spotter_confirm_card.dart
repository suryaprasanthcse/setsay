import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.g.dart';
import 'spotter_button.dart';
import 'spotter_card.dart';

/// Shows a candidate set and keeps Save separate from the editing actions.
class SpotterConfirmCard extends StatefulWidget {
  const SpotterConfirmCard({
    super.key,
    required this.exercise,
    required this.fields,
    required this.onSave,
    required this.onEdit,
    required this.onRerecord,
    required this.onDiscard,
    this.enableSaveHaptics = true,
  });

  final String exercise;
  final Widget fields;

  /// Returns true after the local save succeeds. The caller presents any error.
  final Future<bool> Function() onSave;
  final VoidCallback onEdit;
  final VoidCallback onRerecord;
  final VoidCallback onDiscard;

  /// Controls the confirmation haptic. Galleries and tests can turn it off.
  final bool enableSaveHaptics;

  @override
  State<SpotterConfirmCard> createState() => _SpotterConfirmCardState();
}

class _SpotterConfirmCardState extends State<SpotterConfirmCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: SpotterMotion.short,
  );
  late final Animation<double> _fade = _entrance.drive(
    CurveTween(curve: SpotterMotion.emphasizedDecelerate),
  );
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = _entrance.upperBound;
    } else if (_entrance.isDismissed) {
      _entrance.forward();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final enableHaptics = widget.enableSaveHaptics;
    setState(() => _saving = true);
    try {
      final saved = await widget.onSave();
      if (saved && enableHaptics) {
        unawaited(HapticFeedback.lightImpact());
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      alwaysIncludeSemantics: true,
      child: SpotterCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                widget.exercise,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: SpotterSpace.md),
            ExcludeFocus(
              excluding: _saving,
              child: IgnorePointer(ignoring: _saving, child: widget.fields),
            ),
            const SizedBox(height: SpotterSpace.lg),
            SpotterButton(
              label: _saving ? 'Saving set…' : 'Save set',
              icon: Icons.check,
              onPressed: _saving ? null : _save,
            ),
            const SizedBox(height: SpotterSpace.sm),
            Wrap(
              spacing: SpotterSpace.sm,
              runSpacing: SpotterSpace.xs,
              children: [
                SpotterButton(
                  label: 'Edit',
                  variant: SpotterButtonVariant.quiet,
                  expand: false,
                  onPressed: _saving ? null : widget.onEdit,
                ),
                SpotterButton(
                  label: 'Re-record',
                  variant: SpotterButtonVariant.quiet,
                  expand: false,
                  onPressed: _saving ? null : widget.onRerecord,
                ),
                SpotterButton(
                  label: 'Discard',
                  variant: SpotterButtonVariant.destructive,
                  expand: false,
                  onPressed: _saving ? null : widget.onDiscard,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
