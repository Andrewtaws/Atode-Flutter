import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/atode_store.dart';
import 'router.dart';
import 'services/reminders.dart';
import 'theme/atode_theme.dart';

/// The root of the Atode app.
class AtodeApp extends StatelessWidget {
  factory AtodeApp({
    Key? key,
    AtodeStore? store,
    Reminders? reminders,
    String? initialLocation,
  }) {
    final s = store ?? AtodeStore.inMemory();
    return AtodeApp._(
      key: key,
      store: s,
      reminders: reminders ?? Reminders(s, NoNotifications()),
      initialLocation: initialLocation,
    );
  }

  AtodeApp._({
    super.key,
    required this.store,
    required this.reminders,
    this.initialLocation,
  }) {
    reminders.onOpen = openReview;
  }

  final AtodeStore store;
  final Reminders reminders;

  /// Where to open, instead of the usual first screen.
  final String? initialLocation;

  /// Onboarding until it's done, then straight to Home.
  late final GoRouter _router = buildRouter(
    initialLocation:
        initialLocation ?? (store.onboarded ? Routes.home : Routes.welcome),
  );

  /// Tapping the reminder opens the review, with Home behind it.
  void openReview() {
    if (!store.onboarded) return;
    _router
      ..go(Routes.home)
      ..push(Routes.review);
  }

  @override
  Widget build(BuildContext context) {
    return AtodeScope(
      store: store,
      child: ReminderScope(
        reminders: reminders,
        child: MaterialApp.router(
          title: 'Atode',
          debugShowCheckedModeBanner: false,
          theme: AtodeTheme.light(),
          routerConfig: _router,
        ),
      ),
    );
  }
}
