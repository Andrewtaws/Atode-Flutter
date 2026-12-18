import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const AtodeApp());
}

/// The root of the Atode app.
///
/// Block 1 only proves the project builds and runs. The theme, navigation
/// and real screens arrive in blocks 2 to 4 of the build plan.
class AtodeApp extends StatelessWidget {
  const AtodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Atode',
      debugShowCheckedModeBanner: false,
      home: StartScreen(),
    );
  }
}

/// A temporary first screen, replaced by Welcome in block 7.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text('Atode', style: textTheme.headlineMedium),
              ),
              const SizedBox(height: 12),
              Text(
                'Park a worry now. Collect it later.',
                style: textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
