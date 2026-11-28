import 'package:arrow_burrow/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

void main() {
  testWidgets('launch, undo, clear, and advance', (tester) async {
    tester.view.physicalSize = const Size(480, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ArrowBurrow());
    expect(find.text('First Tracks'), findsOneWidget);

    final right = find.bySemanticsLabel('right arrow, row 2, column 2');
    await tester.tap(right);
    await tester.pumpAndSettle();
    expect(find.text('1 arrow left  •  1 move'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(right, findsOneWidget);

    await tester.tap(right);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('right arrow, row 3, column 3'));
    await tester.pumpAndSettle();
    expect(find.text('Burrow cleared!'), findsOneWidget);

    await tester.tap(find.text('Next level'));
    await tester.pumpAndSettle();
    expect(find.text('The Wrong Turn'), findsOneWidget);
  });

  testWidgets('main screen links open the three information screens', (
    tester,
  ) async {
    await tester.pumpWidget(const ArrowBurrow());
    for (final title in [
      'Privacy Policy',
      'Terms and Conditions',
      'Contact Us',
    ]) {
      await tester.tap(find.text(title));
      await tester.runAsync(() async {
        await tester.pumpAndSettle();
      });
      expect(find.text(title), findsOneWidget);
      await tester.pageBack();
      await tester.runAsync(() async {
        await tester.pumpAndSettle();
      });
    }
  });
}
