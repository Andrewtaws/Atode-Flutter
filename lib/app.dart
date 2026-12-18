import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme/atode_theme.dart';

/// The root of the Atode app.
class AtodeApp extends StatelessWidget {
  AtodeApp({super.key, String initialLocation = Routes.welcome})
    : _router = buildRouter(initialLocation: initialLocation);

  final GoRouter _router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Atode',
      debugShowCheckedModeBanner: false,
      theme: AtodeTheme.light(),
      routerConfig: _router,
    );
  }
}
