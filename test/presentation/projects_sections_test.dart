import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/app.dart';
import 'package:portfolio/core/data/content.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/localization/locale_controller.dart';
import 'package:portfolio/core/project_view/project_view_controller.dart';
import 'package:portfolio/core/theme/theme_controller.dart';
import 'package:portfolio/presentation/widgets/device_capture.dart';
import 'package:portfolio/presentation/widgets/nav_bar.dart';
import 'package:portfolio/presentation/widgets/store_badges.dart';
import 'package:portfolio/presentation/widgets/tech_chip.dart';
import 'package:portfolio/presentation/widgets/type_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_video_player_test.dart' show FakeVideoPlatform;

late Content content;

/// The featured projects, in the order the wall shows them.
const _featuredSlugs = [
  'egypt-abroad',
  'egypt-consulate-apps',
  'new-courier-app',
  'alkharj-business-guide',
  'remix',
  'daily-tasks',
];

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
    'projectView': 'wall',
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
      projectViewController: ProjectViewController(prefs),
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
      'the featured projects are a gallery wall${arabic ? ', mirrored in Arabic' : ''}',
      (tester) async {
        await pumpApp(tester, arabic: arabic);
        final scroll = tester
            .state<ScrollableState>(find.byType(Scrollable).first)
            .position;

        final plates = <double>[];
        final widths = <double>[];
        for (final slug in _featuredSlugs) {
          final plate = find.descendant(
            of: find.byKey(ValueKey('gallery-band-$slug')),
            matching: find.byType(DeviceCapture),
          );
          for (var i = 0; i < 30 && plate.evaluate().isEmpty; i++) {
            scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
            await pumpFrames(tester, 2);
          }
          await pumpFrames(tester);
          expect(plate, findsOneWidget, reason: 'band $slug');
          plates.add(tester.getTopLeft(plate).dx);
          widths.add(
            tester.getSize(find.byKey(ValueKey('gallery-band-$slug'))).width,
          );
        }

        // Every band is the same width: the wall is a wall.
        for (final width in widths) {
          expect(width, closeTo(widths.first, 0.1));
        }
        // Consecutive bands alternate sides, and the alternation mirrors: the
        // plate of an even band always leads on the start side.
        for (var i = 0; i + 1 < plates.length; i++) {
          expect(
            plates[i] < plates[i + 1],
            i.isEven != arabic,
            reason: 'band $i should alternate',
          );
        }
        await unmount(tester);
      },
    );
  }

  testWidgets('a band on screen at first layout is not stuck at its entrance opacity', (
    tester,
  ) async {
    await pumpApp(tester);
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    final band = find.byKey(const ValueKey('gallery-band-egypt-abroad'));
    for (var i = 0; i < 30 && band.evaluate().isEmpty; i++) {
      scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
      await pumpFrames(tester, 2);
    }
    // Put the band's top at the top of the viewport: that is where it reads
    // as fully settled.
    final bandTop = tester.getTopLeft(band).dy;
    scroll.jumpTo((scroll.pixels + bandTop).clamp(0, scroll.maxScrollExtent));
    await pumpFrames(tester, 4);
    final opacities = tester.widgetList<Opacity>(
      find.descendant(of: band, matching: find.byType(Opacity)),
    );
    expect(opacities, isNotEmpty);
    // 0.25 is the value of a band that never received its first pass.
    expect(
      opacities.any((o) => o.opacity > 0.25),
      isTrue,
      reason: 'the first progress pass must run without a scroll',
    );
    expect(opacities.any((o) => o.opacity == 1.0), isTrue);
    await unmount(tester);
  });

  testWidgets('reduced motion flattens every band', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await pumpApp(tester);
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    final band = find.byKey(const ValueKey('gallery-band-egypt-abroad'));
    for (var i = 0; i < 30 && band.evaluate().isEmpty; i++) {
      scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
      await pumpFrames(tester, 2);
    }
    await pumpFrames(tester);
    final opacities = tester.widgetList<Opacity>(
      find.descendant(of: band, matching: find.byType(Opacity)),
    );
    for (final opacity in opacities) {
      expect(opacity.opacity, 1.0);
    }
    // No parallax: the plate and the row are not translated.
    for (final transform in tester.widgetList<Transform>(
      find.descendant(of: band, matching: find.byType(Transform)),
    )) {
      expect(transform.transform.getTranslation().y, 0);
    }
    await unmount(tester);
  });

  testWidgets('the media-less projects show the designed fallback tile', (
    tester,
  ) async {
    await pumpApp(tester);
    final scroll = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    for (final slug in const ['new-courier-app', 'alkharj-business-guide']) {
      final band = find.byKey(ValueKey('gallery-band-$slug'));
      for (var i = 0; i < 30 && band.evaluate().isEmpty; i++) {
        scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
        await pumpFrames(tester, 2);
      }
      await pumpFrames(tester);
      expect(
        find.descendant(of: band, matching: find.byType(TypeTile)),
        findsOneWidget,
        reason: slug,
      );
    }
    await unmount(tester);
  });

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

  testWidgets('the landing wall shows no store badges; they live on the page', (
    tester,
  ) async {
    await pumpApp(tester);
    // The gallery wall keeps the text; the store links moved to the project
    // page, where all eight of them fit.
    expect(find.byType(StoreBadges), findsNothing);
    expect(find.text('Google Play'), findsNothing);
    expect(find.text('App Store'), findsNothing);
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
