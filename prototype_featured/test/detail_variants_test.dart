import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:featured_prototype/variant_i.dart';
import 'package:featured_prototype/variant_j.dart';
import 'package:featured_prototype/variant_k.dart';
import 'package:featured_prototype/variant_l.dart';

Widget host(Widget child) => MaterialApp(
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('variant I builds', (tester) async {
    await tester.pumpWidget(host(VariantI(pageScroll: _FakeScroll())));
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('variant J builds', (tester) async {
    await tester.pumpWidget(host(const VariantJ()));
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('variant K builds', (tester) async {
    await tester.pumpWidget(host(VariantK(pageScroll: _FakeScroll())));
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('variant L builds', (tester) async {
    await tester.pumpWidget(host(const VariantL()));
    await tester.pump(const Duration(milliseconds: 100));
  });
}

/// A scroll controller that is never attached to a viewport.
class _FakeScroll extends ScrollController {}

