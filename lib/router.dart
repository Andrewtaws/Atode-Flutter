import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import 'screens/component_gallery.dart';
import 'screens/help_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/onboarding/first_worry_screen.dart';
import 'screens/onboarding/how_it_works_screen.dart';
import 'screens/onboarding/ticket_screen.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'screens/onboarding/worry_time_screen.dart';
import 'screens/park/quick_add_screen.dart';
import 'screens/review/review_done_screen.dart';
import 'screens/review/review_screen.dart';
import 'screens/review/review_worry_screens.dart';

/// Every screen in version 1, by its address.
///
abstract final class Routes {
  // Onboarding (blocks 7 to 9)
  static const welcome = '/';
  static const howItWorks = '/how-it-works';
  static const worryTime = '/worry-time';
  static const firstWorry = '/first-worry';
  static const ticket = '/ticket';

  /// The ticket for a parked worry.
  static String ticketFor(int number, {bool quickAdd = false}) =>
      '$ticket?t=$number${quickAdd ? '&from=add' : ''}';

  /// "Edit my thought" for a parked worry.
  static String editWorry(int number) => '$firstWorry?edit=$number';

  // Everyday use (blocks 10 and 11)
  static const home = '/home';
  static const quickAdd = '/add';

  // Review (blocks 13 to 15)
  static const review = '/review';
  static const reviewStillAffects = '/review/still-affects';
  static const reviewWhatCanBeDone = '/review/what-can-be-done';
  static const reviewDone = '/review/done';
  static const pastWorryPath = '/review/past';

  /// Reviewing one parked worry.
  static String reviewWorry(int number) => '$reviewStillAffects?t=$number';

  /// Step 2 of reviewing one parked worry.
  static String reviewAct(int number) => '$reviewWhatCanBeDone?t=$number';

  /// The end of a review: [outcome] is an [Outcome] name, or "again".
  static String reviewDoneWith(String outcome) =>
      '$reviewDone?outcome=$outcome';

  /// Reading one reviewed worry.
  static String pastWorry(int number) => '$pastWorryPath?t=$number';

  // Support (block 5)
  static const help = '/help';

  // Every component on one screen. Debug builds only.
  static const components = '/components';
}

GoRouter buildRouter({String initialLocation = Routes.welcome}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: Routes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: Routes.howItWorks,
        builder: (context, state) => const HowItWorksScreen(),
      ),
      GoRoute(
        path: Routes.worryTime,
        builder: (context, state) => const WorryTimeScreen(),
      ),
      GoRoute(
        path: Routes.firstWorry,
        builder: (context, state) => FirstWorryScreen(
          editTicket: int.tryParse(state.uri.queryParameters['edit'] ?? ''),
        ),
      ),
      GoRoute(
        path: Routes.ticket,
        builder: (context, state) => TicketScreen(
          ticket: int.tryParse(state.uri.queryParameters['t'] ?? '') ?? 0,
          fromQuickAdd: state.uri.queryParameters['from'] == 'add',
        ),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: Routes.quickAdd,
        builder: (context, state) => const QuickAddScreen(),
      ),
      GoRoute(
        path: Routes.review,
        builder: (context, state) =>
            ReviewScreen(showPast: state.uri.queryParameters['tab'] == 'past'),
      ),
      GoRoute(
        path: Routes.pastWorryPath,
        builder: (context, state) => PastWorryScreen(
          ticket: int.tryParse(state.uri.queryParameters['t'] ?? ''),
        ),
      ),
      GoRoute(
        path: Routes.reviewStillAffects,
        builder: (context, state) => ReviewStillAffectsScreen(
          ticket: int.tryParse(state.uri.queryParameters['t'] ?? ''),
        ),
      ),
      GoRoute(
        path: Routes.reviewWhatCanBeDone,
        builder: (context, state) => ReviewWhatCanBeDoneScreen(
          ticket: int.tryParse(state.uri.queryParameters['t'] ?? ''),
        ),
      ),
      GoRoute(
        path: Routes.reviewDone,
        builder: (context, state) =>
            ReviewDoneScreen(outcome: state.uri.queryParameters['outcome']),
      ),
      GoRoute(
        path: Routes.help,
        builder: (context, state) => const HelpScreen(),
      ),
      if (kDebugMode)
        GoRoute(
          path: Routes.components,
          builder: (context, state) => const ComponentGalleryScreen(),
        ),
    ],
  );
}
