import 'package:atode/app.dart';
import 'package:atode/router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 200);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Welcome', () {
    testWidgets('shows the Figma copy and the safety note', (tester) async {
      await tester.pumpWidget(AtodeApp());
      for (final text in [
        'Welcome to Atode',
        'Hand one over, and collect it later, like a coat in a cloakroom.',
        'A technique from cognitive behavioural therapy (CBT).',
        'How does it work?',
        'Atode isn’t for emergencies.',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });

    testWidgets('a screen reader reads the heading first, then help', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(AtodeApp());
      await tester.pumpAndSettle();
      final labels = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.label)
          .where((label) => label.isNotEmpty)
          .toList();
      expect(labels.first, 'Welcome to Atode');
      expect(labels[1], 'I need help now');
      handle.dispose();
    });

    testWidgets('Get started opens How it works', (tester) async {
      await tester.pumpWidget(AtodeApp());
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Get started'),
      );
      expect(find.text('How it works'), findsOneWidget);
    });

    testWidgets('"How does it work?" opens How it works', (tester) async {
      await tester.pumpWidget(AtodeApp());
      await tapVisible(tester, find.text('How does it work?'));
      expect(find.text('How it works'), findsOneWidget);
    });
  });

  group('How it works', () {
    testWidgets('reads each step as one item, in order', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(AtodeApp(initialLocation: Routes.howItWorks));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Notice it')).label,
        'Step 1.\nNotice it\nA worry pops up while you’re busy.',
      );
      final labels = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.label)
          .toList();
      final steps = [
        for (final n in [1, 2, 3])
          labels.indexWhere((label) => label.startsWith('Step $n.')),
      ];
      expect(steps, everyElement(isNonNegative));
      expect(steps, orderedEquals([...steps]..sort()));
      handle.dispose();
    });

    testWidgets('Back returns to Welcome, Get started goes on', (tester) async {
      await tester.pumpWidget(AtodeApp());
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Get started'),
      );
      await tapVisible(tester, find.text('Back'));
      expect(find.text('Welcome to Atode'), findsOneWidget);

      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Get started'),
      );
      await tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Get started'),
      );
      expect(
        find.text('When should you collect your worries?'),
        findsOneWidget,
      );
    });
  });
}
