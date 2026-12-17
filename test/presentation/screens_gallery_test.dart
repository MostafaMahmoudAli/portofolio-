import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/data/content.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/models/localized_text.dart';
import 'package:portfolio/core/models/project_screen.dart';
import 'package:portfolio/core/theme/app_colors.dart';
import 'package:portfolio/l10n/app_localizations.dart';
import 'package:portfolio/presentation/pages/project_page.dart';
import 'package:portfolio/presentation/widgets/device_capture.dart';
import 'package:portfolio/presentation/widgets/project_placeholder.dart';
import 'package:portfolio/presentation/widgets/screens_viewer.dart';
import 'package:portfolio/presentation/widgets/type_tile.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_page_test.dart' as helpers;
import 'project_video_player_test.dart' show FakeVideoPlatform, imageUrl;

List<ProjectScreen> screens([int count = 8]) => [
  for (var i = 0; i < count; i++)
    ProjectScreen(
      src: 'media/test/screens/$i.jpg',
      caption: i.isEven
          ? LocalizedText(en: 'Screen ${i + 1}', ar: 'الشاشة ${i + 1}')
          : null,
    ),
];

/// The rail under the device stage: one thumbnail per screen.
Finder rail() => find.byKey(const ValueKey('device-rail'));

/// The rail's thumbnails, in reading order.
Finder thumbs() =>
    find.descendant(of: rail(), matching: find.byType(InkWell));

/// The rail thumbnail of the screen at [index], found by the frame it shows
/// so it stays the same thumbnail however the rail is scrolled.
Finder thumbFor(int index) => find.ancestor(
  of: find.descendant(
    of: rail(),
    matching: find.byWidgetPredicate(
      (w) =>
          w is Image &&
          (imageUrl(w) ?? '').endsWith('/media/test/screens/$index.jpg'),
    ),
  ),
  matching: find.byType(InkWell),
);

/// Opens the project page of a project with [count] screens.
Future<void> pumpStage(
  WidgetTester tester, {
  double width = 375,
  String language = 'en',
  bool reduced = true,
  int count = 8,
}) async {
  final project = helpers.testProject(0, screens: screens(count));
  await helpers.pumpPage(
    tester,
    location: '/projects/${project.slug}',
    width: width,
    language: language,
    reducedMotion: reduced,
    data: Content(profile: helpers.content.profile, projects: [project]),
  );
}

/// Scrolls the page so [target] is clear of the floating navigation bar,
/// which would otherwise swallow the tap.
Future<void> bringIntoView(WidgetTester tester, Finder target) async {
  final page = tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position;
  final rect = tester.getRect(target);
  if (rect.top < 80 || rect.bottom > 860) {
    page.jumpTo(page.pixels + rect.top - 300);
    await helpers.frames(tester, 2);
  }
}

/// Picks the frame in the rail and lets the stage settle on it.
Future<void> selectFrame(WidgetTester tester, int index) async {
  final thumb = thumbFor(index);
  await bringIntoView(tester, thumb);
  await tester.tap(thumb);
  await helpers.frames(tester);
}

/// Opens the full-screen viewer on the frame the stage is showing.
Future<void> openViewer(WidgetTester tester) async {
  final capture = find.byType(DeviceCapture);
  await bringIntoView(tester, capture);
  await tester.tap(capture);
  await helpers.frames(tester);
}

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  helpers.content = await const ContentRepository().load();
  setUp(() {
    VideoPlayerPlatform.instance = FakeVideoPlatform();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  testWidgets('the stage shows one frame with a rail of thumbnails', (
    tester,
  ) async {
    await pumpStage(tester, count: 3);
    expect(find.byType(DeviceCapture), findsOneWidget);
    expect(rail(), findsOneWidget);
    expect(thumbs(), findsNWidgets(3));
    final capture = tester.widget<DeviceCapture>(find.byType(DeviceCapture));
    expect(capture.src, 'media/test/screens/0.jpg');
    await selectFrame(tester, 1);
    // The stage now shows the second screen.
    expect(
      tester.widget<DeviceCapture>(find.byType(DeviceCapture)).src,
      'media/test/screens/1.jpg',
    );
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('a non-featured project shows its screens and opens the second', (
    tester,
  ) async {
    final project = helpers.testProject(
      0,
      featured: false,
      screens: screens(2),
    );
    await helpers.pumpPage(
      tester,
      location: '/projects/${project.slug}',
      data: Content(
        profile: helpers.content.profile,
        projects: [helpers.content.projects.first, project],
      ),
      reducedMotion: true,
    );
    expect(rail(), findsOneWidget);
    await selectFrame(tester, 1);
    await openViewer(tester);
    expect(find.byType(ScreensViewer), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the capture opens the viewer on the frame the stage shows', (
    tester,
  ) async {
    await pumpStage(tester, count: 3);
    await selectFrame(tester, 2);
    await openViewer(tester);
    expect(find.byType(ScreensViewer), findsOneWidget);
    expect(find.text('3 / 3'), findsOneWidget);
    expect(find.text('Screen 3'), findsOneWidget);
    // A missing image falls back to the designed placeholder.
    expect(
      find.descendant(
        of: find.byType(ScreensViewer),
        matching: find.byType(ProjectPlaceholder),
      ),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('closing the viewer returns to the project page', (
    tester,
  ) async {
    await pumpStage(tester, count: 3);
    await openViewer(tester);
    expect(find.byType(ScreensViewer), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('close-screens')));
    await helpers.frames(tester);
    expect(find.byType(ScreensViewer), findsNothing);
    expect(find.byType(ProjectPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
      'swipes, arrows, keyboard and semantics follow $language reading direction',
      (tester) async {
        final semantics = tester.ensureSemantics();
        try {
          await pumpStage(tester, language: language, count: 8);
          await selectFrame(tester, 2);
          await openViewer(tester);
          final l10n = AppLocalizations.of(
            tester.element(find.byType(ScreensViewer)),
          );
          expect(
            find.descendant(
              of: find.byType(ScreensViewer),
              matching: find.bySemanticsLabel(l10n.screenshotOf(3, 8)),
            ),
            findsOneWidget,
          );
          final rtl = language == 'ar';
          final prevX = tester
              .getCenter(find.byKey(const ValueKey('previous-screen')))
              .dx;
          final nextX = tester
              .getCenter(find.byKey(const ValueKey('next-screen')))
              .dx;
          expect(prevX < nextX, !rtl);
          await tester.drag(
            find.byKey(const ValueKey('screens-pages')),
            Offset(rtl ? 300 : -300, 0),
          );
          await helpers.frames(tester, 16);
          expect(find.text('4 / 8'), findsOneWidget);
          await tester.sendKeyEvent(
            rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
          );
          await helpers.frames(tester);
          expect(find.text('3 / 8'), findsOneWidget);
          await tester.sendKeyEvent(
            rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
          );
          await helpers.frames(tester);
          expect(find.text('4 / 8'), findsOneWidget);
          await tester.tap(find.byKey(const ValueKey('previous-screen')));
          await helpers.frames(tester);
          expect(find.text('3 / 8'), findsOneWidget);
          await tester.tap(find.byKey(const ValueKey('next-screen')));
          await helpers.frames(tester);
          expect(find.text('4 / 8'), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await helpers.frames(tester);
          expect(find.byType(ScreensViewer), findsNothing);
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets('arrows disappear at both ends in $language', (tester) async {
      await pumpStage(tester, language: language, count: 8);
      await openViewer(tester);
      expect(find.byKey(const ValueKey('previous-screen')), findsNothing);
      for (var i = 0; i < 7; i++) {
        await tester.sendKeyEvent(
          language == 'ar'
              ? LogicalKeyboardKey.arrowLeft
              : LogicalKeyboardKey.arrowRight,
        );
        await helpers.frames(tester, 2);
      }
      expect(find.text('8 / 8'), findsOneWidget);
      expect(find.byKey(const ValueKey('next-screen')), findsNothing);
      expect(find.byKey(const ValueKey('previous-screen')), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await helpers.frames(tester);
    });
  }

  testWidgets('browser/system Back closes the dialog, not the project', (
    tester,
  ) async {
    await pumpStage(tester, count: 3);
    await openViewer(tester);
    await tester.binding.handlePopRoute();
    await helpers.frames(tester);
    expect(find.byType(ScreensViewer), findsNothing);
    expect(find.byType(ProjectPage), findsOneWidget);
  });

  for (final reduced in [false, true]) {
    testWidgets('viewer fade duration respects reduced motion $reduced', (
      tester,
    ) async {
      await pumpStage(tester, reduced: reduced, count: 3);
      await openViewer(tester);
      final route = ModalRoute.of(tester.element(find.byType(ScreensViewer)))!;
      expect(
        route.transitionDuration,
        reduced ? Duration.zero : const Duration(milliseconds: 200),
      );
      expect(route.reverseTransitionDuration, route.transitionDuration);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await helpers.frames(tester);
    });
  }

  testWidgets('the rail is lazy, square and scrolls sideways', (tester) async {
    await pumpStage(tester, count: 1000);
    expect(rail(), findsOneWidget);
    // The rail builds only the thumbnails that fit on screen.
    expect(thumbs().evaluate().length, lessThan(20));
    final size = tester.getSize(thumbs().first);
    expect(size.width, closeTo(46, 0.1));
    expect(size.height, closeTo(46, 0.1));
    final position = tester
        .state<ScrollableState>(
          find.descendant(of: rail(), matching: find.byType(Scrollable)).first,
        )
        .position;
    await tester.drag(rail(), const Offset(-190, 0));
    await helpers.frames(tester);
    expect(position.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the selected thumbnail is marked with the accent ink', (
    tester,
  ) async {
    await pumpStage(tester, count: 3);
    Color borderOf(int index) => (tester
                .widget<AnimatedContainer>(
                  find
                      .descendant(
                        of: thumbFor(index),
                        matching: find.byType(AnimatedContainer),
                      )
                      .first,
                )
                .decoration as BoxDecoration)
            .border!
            .top
            .color;
    expect(borderOf(0), AppPalette.light.accentInk);
    expect(borderOf(1), AppPalette.light.surfaceBorder);
    await selectFrame(tester, 1);
    expect(borderOf(0), AppPalette.light.surfaceBorder);
    expect(borderOf(1), AppPalette.light.accentInk);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  for (final width in [375.0, 768.0, 1440.0]) {
    for (final language in ['en', 'ar']) {
      testWidgets('project screens and viewer fit $width in $language', (
        tester,
      ) async {
        await pumpStage(tester, width: width, language: language, count: 8);
        await selectFrame(tester, 2);
        await openViewer(tester);
        expect(find.text('3 / 8'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('close-screens')));
        await helpers.frames(tester);
        await helpers.unmount(tester);
      });
    }
  }

  testWidgets('a project without screens shows no rail, only a type tile', (
    tester,
  ) async {
    final project = helpers.testProject(1);
    await helpers.pumpPage(
      tester,
      location: '/projects/${project.slug}',
      data: Content(profile: helpers.content.profile, projects: [project]),
      reducedMotion: true,
    );
    expect(rail(), findsNothing);
    expect(find.byType(TypeTile), findsOneWidget);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });
}
