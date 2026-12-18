import 'package:atode/app.dart';
import 'package:atode/router.dart';
import 'package:atode/services/contact_launcher.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late List<Uri> launched;
  var canOpen = true;

  setUp(() {
    launched = [];
    canOpen = true;
    ContactLauncher.launch = (uri) async {
      launched.add(uri);
      return canOpen;
    };
  });

  Future<void> openHelp(WidgetTester tester) async {
    await tester.pumpWidget(AtodeApp(initialLocation: Routes.home));
    await tester.tap(find.text('I need help now'));
    await tester.pumpAndSettle();
  }

  Future<void> tapLine(WidgetTester tester, String label) async {
    final button = find.text(label);
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('lists all four support lines under their headings', (
    tester,
  ) async {
    await openHelp(tester);
    for (final text in [
      'These are free and confidential.',
      'In danger right now',
      'Call 999',
      'Need urgent mental health help',
      'Call NHS 111, then choose option 2',
      'Want to talk to someone',
      'Call Samaritans · 116 123',
      'Prefer to text',
      'Text SHOUT to 85258',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('each button opens the right number', (tester) async {
    await openHelp(tester);
    await tapLine(tester, 'Call 999');
    await tapLine(tester, 'Call NHS 111, then choose option 2');
    await tapLine(tester, 'Call Samaritans · 116 123');
    await tapLine(tester, 'Text SHOUT to 85258');
    expect(launched.map((u) => u.toString()), [
      'tel:999',
      'tel:111',
      'tel:116123',
      'sms:85258?body=SHOUT',
    ]);
  });

  testWidgets('section names are headings and numbers are read digit by '
      'digit', (tester) async {
    final handle = tester.ensureSemantics();
    await openHelp(tester);
    expect(
      tester.getSemantics(find.text('In danger right now')),
      matchesSemantics(label: 'In danger right now', isHeader: true),
    );
    expect(
      find.semantics.byPredicate(
        (node) => node.label == 'Call Samaritans on 1 1 6, 1 2 3',
      ),
      findsOne,
    );
    handle.dispose();
  });

  testWidgets('when the phone app cannot open, the number is shown and '
      'stays', (tester) async {
    canOpen = false;
    await openHelp(tester);
    await tapLine(tester, 'Call Samaritans · 116 123');
    const message =
        'This device can’t call 116123. Use another phone to call 116123.';
    expect(find.text(message), findsOneWidget);
    await tester.pump(const Duration(minutes: 5));
    expect(find.text(message), findsOneWidget);
  });

  testWidgets('"I need help now" here moves focus to "Call 999"', (
    tester,
  ) async {
    await openHelp(tester);
    await tester.tap(find.text('I need help now'));
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus;
    expect(focused?.debugLabel, 'Call 999');
    expect(find.text('You don’t have to carry this alone'), findsOneWidget);
  });

  testWidgets('"I’m OK, back to Atode" goes back', (tester) async {
    await openHelp(tester);
    await tapLine(tester, 'I’m OK, back to Atode');
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('the Welcome safety note opens help', (tester) async {
    await tester.pumpWidget(AtodeApp());
    final link = find.text(
      'If you’re not safe, get help now',
      findRichText: true,
    );
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.text('You don’t have to carry this alone'), findsOneWidget);
  });
}
