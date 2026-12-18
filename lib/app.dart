import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/atode_store.dart';
import 'router.dart';
import 'theme/atode_theme.dart';

/// The root of the Atode app.
class AtodeApp extends StatelessWidget {
  AtodeApp({super.key, AtodeStore? store, this.initialLocation})
    : store = store ?? AtodeStore.inMemory();

  final AtodeStore store;

  /// Where to open, instead of the usual first screen.
  final String? initialLocation;

  /// Onboarding until it's done, then straight to Home.
  late final GoRouter _router = buildRouter(
    initialLocation:
        initialLocation ?? (store.onboarded ? Routes.home : Routes.welcome),
  );

  @override
  Widget build(BuildContext context) {
    return AtodeScope(
      store: store,
      child: MaterialApp.router(
        title: 'Atode',
        debugShowCheckedModeBanner: false,
        theme: AtodeTheme.light(),
        routerConfig: _router,
      ),
    );
  }
}
