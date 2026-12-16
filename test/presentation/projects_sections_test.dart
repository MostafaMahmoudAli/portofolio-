import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/core/data/content.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/localization/locale_controller.dart';
import 'package:portfolio/core/theme/theme_controller.dart';
import 'package:portfolio/presentation/widgets/nav_bar.dart';
import 'package:portfolio/presentation/widgets/tech_chip.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_page_test.dart' as helpers;
import 'project_video_player_test.dart' show FakeVideoPlatform;

late Content content;

Future<void> pumpFrames(WidgetTester tester, [int frames = 12]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(1440, 900),
  bool arabic = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'languageCode': arabic ? 'ar' : 'en',
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    PortfolioApp(
      content: content,
      themeController: ThemeController(prefs),
      localeController: LocaleController(
        prefs,
        platformLocale: const Locale('en'),
      ),
    ),
  );
  await pumpFrames(tester);
}

/// Unmount so video controllers and their timers are gone before the test ends.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await pumpFrames(tester, 2);
}

double centerX(WidgetTester tester, Finder finder) =>
    tester.getCenter(finder).dx;

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  content = await const ContentRepository().load();

  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });
  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  for (final width in [375.0, 768.0, 1440.0]) {
    for (final arabic in [false, true]) {
      testWidgets(
        'no layout errors anywhere on the page at $width px, ${arabic ? 'Arabic' : 'English'}',
        (tester) async {
          await pumpApp(tester, size: Size(width, 900), arabic: arabic);
          final scroll = tester
              .state<ScrollableState>(find.byType(Scrollable).first)
              .position;
          for (var y = 0.0; y < scroll.maxScrollExtent + 500; y += 500) {
            scroll.jumpTo(y.clamp(0, scroll.maxScrollExtent));
            await pumpFrames(tester, 4);
            expect(tester.takeException(), isNull, reason: 'at offset $y');
          }
          await unmount(tester);
        },
      );
    }
  }

  for (final arabic in [false, true]) {
    testWidgets(
      'the featured projects fan out${arabic ? ', mirrored in Arabic' : ''}',
      (tester) async {
        await pumpApp(tester, arabic: arabic);
        // Scroll the depth stack into view.
        final stage = find.byKey(const ValueKey('featured-stage'));
        for (var i = 0; i < 40 && stage.evaluate().isEmpty; i++) {
          await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
          await pumpFrames(tester, 2);
        }
        await tester.ensureVisible(stage);
        await pumpFrames(tester);
        expect(stage, findsOneWidget);

        final first = find.byKey(
          const ValueKey('featured-card-egypt-abroad'),
        );
        final second = find.byKey(
          const ValueKey('featured-card-egypt-consulate-apps'),
        );
        expect(first, findsOneWidget);
        expect(second, findsOneWidget);

        // The second project sits on the reading-direction side of the first.
        final firstX = tester.getRect(first).center.dx;
        final secondX = tester.getRect(second).center.dx;
        if (arabic) {
          expect(secondX, lessThan(firstX));
        } else {
          expect(secondX, greaterThan(firstX));
        }
        await unmount(tester);
      },
    );
  }

  testWidgets('tech chips hug their label instead of filling the row', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.ensureVisible(
      find.byType(TechChip, skipOffstage: false).first,
    );
    await pumpFrames(tester);
    final chip = find.byType(TechChip).first;
    final label = find.descendant(of: chip, matching: find.byType(Text));
    expect(
      tester.getSize(chip).width,
      closeTo(tester.getSize(label).width + 26, 0.1),
    );
    await unmount(tester);
  });

  testWidgets('store links are grouped under their label', (tester) async {
    // The landing page is a poster still only, so the store links live on
    // the project page now.
    await helpers.pumpPage(
      tester,
      location: '/projects/egypt-consulate-apps',
      width: 1440,
      data: content,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('store-city-Kuwait')),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpFrames(tester);
    // Every city keeps its own pair of badges under its label.
    for (final city in ['Kuwait', 'Riyadh', 'Jeddah', 'Milan']) {
      expect(find.text(city), findsOneWidget);
    }
    expect(find.text('Google Play'), findsAtLeast(4));
    expect(find.text('App Store'), findsAtLeast(4));
    await unmount(tester);
  });

  testWidgets('the Projects nav link scrolls to the featured header', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(
      find.descendant(of: find.byType(NavBar), matching: find.text('Projects')),
    );
    await pumpFrames(tester, 20);
    final header = find.text('Featured Projects');
    expect(header, findsOneWidget);
    final top = tester.getTopLeft(header).dy;
    expect(top, inInclusiveRange(0, 300));
    await unmount(tester);
  });
}
