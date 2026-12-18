import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/atode_store.dart';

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
  runApp(AtodeApp(store: store));
}
