// Smoke test: the prototype shell builds and the variant switcher renders.
import 'package:flutter_test/flutter_test.dart';

import 'package:featured_prototype/main.dart';

void main() {
  testWidgets('prototype shell renders the first variant', (tester) async {
    await tester.pumpWidget(const ProtoApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Featured Projects'), findsWidgets);
    expect(find.text('A · Spotlight Bento'), findsOneWidget);
  });

  testWidgets('switching to variant B swaps the section', (tester) async {
    await tester.pumpWidget(const ProtoApp());
    await tester.pump(const Duration(milliseconds: 100));

    // The variant chips live in a horizontal scroller, so the chip has to be
    // brought into view before it can be tapped.
    final chip = find.text('B · Editorial Filmstrip');
    await tester.ensureVisible(chip);
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(chip);
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('Variant B · Editorial Filmstrip'),
      findsOneWidget,
    );
  });
}
