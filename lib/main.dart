import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/atode_store.dart';
import 'services/phone_notifications.dart';
import 'services/reminders.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AtodeStore store;
  try {
    store = await AtodeStore.open();
  } on Object catch (error) {
    // If the phone's storage can't be opened, still start, so the help
    // screen is always there. Nothing is kept until the next start.
    debugPrint('Atode: storage unavailable ($error)');
    store = AtodeStore.inMemory();
  }
  final reminders = Reminders(store, PhoneNotifications());
  await reminders.start();
  final fromReminder = await reminders.launchedFromReminder();
  final app = AtodeApp(store: store, reminders: reminders);
  runApp(app);
  if (fromReminder) {
    WidgetsBinding.instance.addPostFrameCallback((_) => app.openReview());
  }
  // Notifications may have been turned on or off in the phone's settings.
  AppLifecycleListener(onResume: reminders.recheck);
}
