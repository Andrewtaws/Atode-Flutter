// Block 16: an accessibility pass over every screen, with real data in it.
//
// Per-screen tests already check headings, tap targets, labels, contrast
// and 200% text. This adds the checks that need the whole app:
// - 2.1.1 Keyboard: Tab reaches every control.
// - 2.4.3 Focus order and 2.4.11 Focus not obscured: each control is on
//   screen when it gets focus.
// - 1.4.10 Reflow: a 320 wide screen at 200% text shows everything without
//   sideways scrolling or anything cut off.
// - Reduced motion: screens change with no animation when the phone's
//   "remove animations" setting is on.
// - 2.5.8 Target size: every control at least 48 by 48 (Android's own
//   guideline, stricter than AA's 24).

import 'package:atode/app.dart';
import 'package:atode/data/atode_store.dart';
import 'package:atode/data/models.dart';
import 'package:atode/router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<AtodeStore> _storeWithData() async {
  var now = DateTime(2026, 12, 21, 12);
  final store = AtodeStore.inMemory(clock: () => now);
  await store.completeOnboarding();
  await store.park(Topic.money, words: 'Will the repair cost more?');
  await store.park(Topic.work);
  final past = await store.park(Topic.health, words: 'Test results');
  now = DateTime(2026, 12, 22, 18, 10);
  await store.review(past.ticket, Outcome.canAct, note: 'Call the GP');
  return store;
}

final screens = {
  'Welcome': Routes.welcome,
  'How it works': Routes.howItWorks,
  'Worry time': Routes.worryTime,
  'First worry': Routes.firstWorry,
  'Ticket': Routes.ticketFor(1),
  'Home': Routes.home,
  'Quick add': Routes.quickAdd,
  'Review list': Routes.review,
  'Past worries': '${Routes.review}?tab=past',
  'Review step 1': Routes.reviewWorry(1),
  'Review step 2': Routes.reviewAct(1),
  'Updated': Routes.reviewDoneWith('canAct'),
  'Past worry': Routes.pastWorry(3),
  'Help': Routes.help,
};

/// Everything a person can operate on the current screen.
List<Element> _controls(WidgetTester tester) => find
    .byWidgetPredicate(
      (w) =>
          (w is ButtonStyleButton && w.enabled) ||
          (w is InkWell && w.onTap != null) ||
          w is TextField ||
          w is Switch,
    )
    .evaluate()
    .toList();

bool _isWithin(Element? inner, Element outer) {
  if (inner == null) return false;
  if (inner == outer) return true;
  var found = false;
  inner.visitAncestorElements((a) {
    if (a == outer) found = true;
    return !found;
  });
  return found;
}

void main() {
  for (final MapEntry(key: name, value: route) in screens.entries) {
    group(name, () {
      testWidgets('Tab reaches every control, each one on screen', (
        tester,
      ) async {
        final store = await _storeWithData();
        await tester.pumpWidget(AtodeApp(store: store, initialLocation: route));
        await tester.pumpAndSettle();
        final controls = _controls(tester);
        expect(controls, isNotEmpty);

        final reached = <Element>[];
        final screen = Offset.zero & tester.view.physicalSize;
        for (var i = 0; i < 80; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          final context = FocusManager.instance.primaryFocus?.context;
          if (context == null) continue;
          final element = context as Element;
          if (reached.contains(element)) break;
          reached.add(element);
          final box = context.findRenderObject()! as RenderBox;
          final rect = box.localToGlobal(Offset.zero) & box.size;
          expect(
            screen.overlaps(rect),
            isTrue,
            reason: 'focus is off screen at ${element.widget}',
          );
        }
        expect(reached.length, greaterThanOrEqualTo(controls.length ~/ 2));
        for (final control in controls) {
          expect(
            reached.any((e) => _isWithin(e, control) || _isWithin(control, e)),
            isTrue,
            reason: 'Tab never reaches ${control.widget}',
          );
        }
      });

      testWidgets('reflows on a 320 wide phone at 200% text', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final handle = tester.ensureSemantics();
        final store = await _storeWithData();
        await tester.pumpWidget(AtodeApp(store: store, initialLocation: route));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    });
  }

  testWidgets('no screen animation when the phone asks for less motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final store = await _storeWithData();
    await tester.pumpWidget(
      AtodeApp(store: store, initialLocation: Routes.home),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('I need help now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    final title = find.text('You don’t have to carry this alone');
    final early = tester.getTopLeft(title);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title), early);
  });
}
