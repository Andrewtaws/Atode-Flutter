import 'package:atode/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the Atode heading', (tester) async {
    await tester.pumpWidget(const AtodeApp());

    expect(find.text('Atode'), findsOneWidget);
    expect(find.text('Park a worry now. Collect it later.'), findsOneWidget);
  });

  testWidgets('the heading is announced as a heading', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const AtodeApp());

    expect(
      tester.getSemantics(find.text('Atode')),
      matchesSemantics(label: 'Atode', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('meets Android tap target and text contrast guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const AtodeApp());

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
