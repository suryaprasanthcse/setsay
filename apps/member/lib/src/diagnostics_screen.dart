import 'package:material_ui/material_ui.dart';

import 'build_info.dart';

/// Diagnostics: which build is running. Later work packages add the outbox,
/// sync state and request IDs here (MASTER_BLUEPRINT.md WP10).
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diagnostics')),
      body: ListView(
        children: const [
          ListTile(
            title: Text('Commit'),
            subtitle: SelectableText(BuildInfo.gitSha, key: Key('diag-commit')),
          ),
          ListTile(
            title: Text('Build mode'),
            subtitle: Text(BuildInfo.buildMode, key: Key('diag-mode')),
          ),
        ],
      ),
    );
  }
}
