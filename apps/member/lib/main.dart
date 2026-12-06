import 'package:material_ui/material_ui.dart';

import 'src/build_info.dart';
import 'src/diagnostics_screen.dart';

void main() {
  runApp(const SpotterApp());
}

/// G0 skeleton of the SPOTTER member app: a home screen and a diagnostics
/// screen that shows the commit this build came from.
class SpotterApp extends StatelessWidget {
  const SpotterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SPOTTER',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SPOTTER'),
        actions: [
          IconButton(
            key: const Key('open-diagnostics'),
            tooltip: 'Diagnostics',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const DiagnosticsScreen(),
              ),
            ),
          ),
        ],
      ),
      body: Center(child: Text('Skeleton build ${BuildInfo.shortSha}')),
    );
  }
}
