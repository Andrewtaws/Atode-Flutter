import 'package:atode/app.dart';
import 'package:atode/router.dart';
import 'package:atode/theme/atode_theme.dart';
import 'package:atode/widgets/buttons.dart';
import 'package:atode/widgets/cards.dart';
import 'package:atode/widgets/choices.dart';
import 'package:atode/widgets/fields.dart';

import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Puts [child] on a themed, scrollable page.
Widget wrap(Widget child) => MaterialApp(
  theme: AtodeTheme.light(),
  home: Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: child,
    ),
  ),
);

const topics = [
  Choice('work', 'My work'),
  Choice('money', 'Money'),
  Choice('someone', 'Someone in my life'),
  Choice('health', 'My health'),
  Choice('else', 'Something else'),
];

void main() {
  group('component gallery', () {
    testWidgets('meets tap target, label and contrast guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(AtodeApp(initialLocation: Routes.components));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    for (final (name, size) in [
      ('small phone', const Size(320, 640)),
      ('landscape', const Size(780, 360)),
    ]) {
      testWidgets('nothing is cut off at 200% text on a $name', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(AtodeApp(initialLocation: Routes.components));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('ChoiceGroup', () {
    testWidgets('reads as radio buttons and selects on tap', (tester) async {
      final handle = tester.ensureSemantics();
      String? value = '18:00';
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => wrap(
            ChoiceGroup<String>(
              label: 'Worry time',
              choices: const [
                Choice('18:00', 'Early evening · 6pm'),
                Choice('20:00', 'After dinner · 8pm'),
              ],
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.text('Early evening · 6pm')),
        matchesSemantics(
          label: 'Early evening · 6pm',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.text('After dinner · 8pm'));
      await tester.pump();
      expect(value, '20:00');
      expect(
        tester
            .getSemantics(find.text('After dinner · 8pm'))
            .flagsCollection
            .isChecked,
        CheckedState.isTrue,
      );
      handle.dispose();
    });
  });

  group('TopicGrid', () {
    testWidgets('two to a row, the odd last tile full width', (tester) async {
      await tester.pumpWidget(
        wrap(
          TopicGrid<String>(
            label: 'Topic',
            choices: topics,
            value: null,
            onChanged: (_) {},
          ),
        ),
      );
      final work = tester.getRect(find.text('My work'));
      final money = tester.getRect(find.text('Money'));
      expect(work.center.dy, money.center.dy);
      final elseTile = tester.getSize(
        find
            .ancestor(
              of: find.text('Something else'),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(elseTile.width, greaterThan(700));
    });

    testWidgets('one to a row at 200% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        wrap(
          TopicGrid<String>(
            label: 'Topic',
            choices: topics,
            value: null,
            onChanged: (_) {},
          ),
        ),
      );
      final work = tester.getRect(find.text('My work'));
      final money = tester.getRect(find.text('Money'));
      expect(money.top, greaterThan(work.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('selection is shown by more than colour', (tester) async {
      await tester.pumpWidget(
        wrap(
          TopicGrid<String>(
            label: 'Topic',
            choices: topics,
            value: 'money',
            onChanged: (_) {},
          ),
        ),
      );
      final style = tester.widget<Text>(find.text('Money')).style;
      expect(style?.fontWeight, FontWeight.w600);
    });
  });

  testWidgets('SwitchRow is one target that reads as a switch', (tester) async {
    final handle = tester.ensureSemantics();
    var on = true;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => wrap(
          SwitchRow(
            title: 'Remind me at 6pm',
            subtitle: 'The reminder never shows your worries.',
            value: on,
            onChanged: (v) => setState(() => on = v),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(Switch)),
      matchesSemantics(
        label: 'Remind me at 6pm\nThe reminder never shows your worries.',
        hasToggledState: true,
        isToggled: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.tap(find.text('Remind me at 6pm'));
    await tester.pump();
    expect(on, isFalse);
    handle.dispose();
  });

  testWidgets('LabeledTextField is named by its visible label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrap(
        const LabeledTextField(
          label: 'A few words (optional)',
          hint: 'Just enough to remember it by',
        ),
      ),
    );
    expect(
      find.semantics.byPredicate(
        (node) =>
            node.getSemanticsData().flagsCollection.isTextField &&
            node.getSemanticsData().label.contains('A few words (optional)'),
      ),
      findsOne,
    );
    handle.dispose();
  });

  testWidgets('LabeledTextField shows an error as text', (tester) async {
    await tester.pumpWidget(
      wrap(
        const LabeledTextField(
          label: 'A few words (optional)',
          errorText: 'Pick a topic or add a few words',
        ),
      ),
    );
    expect(find.text('Pick a topic or add a few words'), findsOneWidget);
  });

  testWidgets('PillButton says when it is selected', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrap(
        PillButton(
          label: 'I can do something',
          selected: true,
          onPressed: () {},
        ),
      ),
    );
    expect(
      find.semantics.byPredicate(
        (node) =>
            node.getSemanticsData().flagsCollection.isSelected ==
                Tristate.isTrue &&
            node.getSemanticsData().label == 'I can do something',
      ),
      findsOne,
    );
    handle.dispose();
  });

  testWidgets('TicketCard reads as one piece, then its two links', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrap(
        TicketCard(
          number: 1,
          topic: 'My work',
          collectAt: '6pm',
          onEdit: () {},
          onUndo: () {},
        ),
      ),
    );
    final label = tester.getSemantics(find.text('Collect at 6pm')).label;
    expect(label, contains('Ticket number 1.'));
    expect(label, contains('Topic: My work.'));
    expect(label, contains('Atode is holding this one'));
    expect(find.widgetWithText(TextButton, 'Undo'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Edit my thought'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('StepCard reads its number, title and body together', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      wrap(
        const StepCard(
          number: 2,
          title: 'Park it',
          body: 'One tap.',
          tone: StepTone.violet,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Park it')).label,
      'Step 2.\nPark it\nOne tap.',
    );
    handle.dispose();
  });

  testWidgets('the help button is at least 48 tall and opens help', (
    tester,
  ) async {
    await tester.pumpWidget(AtodeApp(initialLocation: Routes.home));
    await tester.pumpAndSettle();
    final size = tester.getSize(find.byType(HelpButton));
    expect(size.height, greaterThanOrEqualTo(48));
    await tester.tap(find.byType(HelpButton));
    await tester.pumpAndSettle();
    expect(find.text('You don’t have to carry this alone'), findsOneWidget);
  });
}
