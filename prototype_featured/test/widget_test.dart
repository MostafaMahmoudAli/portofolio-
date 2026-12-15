// Smoke test: the prototype shell builds and the variant switcher renders.
import 'package:flutter_test/flutter_test.dart';

import 'package:featured_prototype/main.dart';

void main() {
  testWidgets('prototype shell renders the first variant', (tester) async {
    await tester.pumpWidget(const ProtoApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Featured Projects'), findsWidgets);
    expect(find.text('A · Spotlight Bento'), findsOneWidget);
  });

  testWidgets('switching to variant B swaps the section', (tester) async {
    await tester.pumpWidget(const ProtoApp());
    await tester.pump(const Duration(milliseconds: 100));

    // The chip rail scrolls horizontally, so B can sit outside the viewport.
    final chip = find.text('B · Editorial Filmstrip');
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('Variant B · Editorial Filmstrip'),
      findsOneWidget,
    );
  });

  testWidgets('the Detail group exposes the detail directions', (
    tester,
  ) async {
    await tester.pumpWidget(const ProtoApp());
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Detail'));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('I · Editorial Case Study'), findsOneWidget);
    expect(find.text('J · Studio Split'), findsOneWidget);
    expect(find.text('L · Segmented Deep Dive'), findsOneWidget);
  });
}
