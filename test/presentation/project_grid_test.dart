import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/project_view/project_view_controller.dart';
import 'package:portfolio/presentation/sections/featured_projects.dart';
import 'package:portfolio/presentation/widgets/glass_card.dart';
import 'package:portfolio/presentation/widgets/phone_frame.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_page_test.dart' as helpers;
import 'project_video_player_test.dart' show FakeVideoPlatform;

/// Scrolls the featured tiles into view.
///
/// The tiles are slivers, so nothing of them is built until the scroll
/// reaches them.
Future<void> showTiles(WidgetTester tester) async {
  final frame = find.byType(PhoneFrame, skipOffstage: false).first;
  for (var i = 0; i < 40 && frame.evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pump();
  }
  await helpers.frames(tester);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    helpers.content = await const ContentRepository().load();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });
  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  for (final arabic in [false, true]) {
    testWidgets(
      'the featured projects are a bento grid${arabic ? ', mirrored in Arabic' : ''}',
      (tester) async {
        await helpers.pumpPage(
          tester,
          location: '/',
          language: arabic ? 'ar' : 'en',
          view: ProjectView.grid,
        );
        await showTiles(tester);
        await tester.ensureVisible(
          find.byType(PhoneFrame, skipOffstage: false).first,
        );
        await helpers.frames(tester);

        final frames = find.byType(PhoneFrame, skipOffstage: false);
        expect(frames.evaluate().length, greaterThanOrEqualTo(5));

        // The first tile is full width; the four small tiles share two
        // columns.
        Finder cardOf(int index) => find
            .ancestor(of: frames.at(index), matching: find.byType(GlassCard))
            .first;
        expect(
          tester.getSize(cardOf(0)).width,
          greaterThan(tester.getSize(cardOf(1)).width),
        );

        final top1 = tester.getTopLeft(frames.at(1));
        final top2 = tester.getTopLeft(frames.at(2));
        final top3 = tester.getTopLeft(frames.at(3));
        // Tiles two and three share the first row, tile four starts the next.
        expect(top1.dy, closeTo(top2.dy, 1));
        expect(top3.dy, greaterThan(top1.dy));
        // And they sit in two columns.
        expect((top1.dx - top2.dx).abs(), greaterThan(100));
        expect(tester.takeException(), isNull);
        await helpers.unmount(tester);
      },
    );
  }

  testWidgets('store links are grouped under their label', (tester) async {
    await helpers.pumpPage(tester, location: '/', view: ProjectView.grid);
    await showTiles(tester);
    await tester.ensureVisible(find.text('Kuwait', skipOffstage: false));
    await helpers.frames(tester);
    // The consulate project is now a small tile: one city pair, all on its
    // page.
    for (final city in ['Kuwait']) {
      expect(find.text(city), findsOneWidget);
    }
    expect(find.text('Google Play'), findsAtLeast(2));
    expect(find.text('App Store'), findsAtLeast(2));
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  for (final width in [375.0, 800.0, 1440.0]) {
    testWidgets('last bento tile fills its row at $width', (tester) async {
      await helpers.pumpPage(
        tester,
        location: '/',
        width: width,
        reducedMotion: true,
        view: ProjectView.grid,
      );
      // The tile can show its title twice, which scrollUntilVisible rejects.
      final title = find.descendant(
        of: find.byType(FeaturedProjectsSection),
        matching: find.text('Daily Tasks'),
      );
      for (var i = 0; i < 40 && title.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pump();
      }
      await helpers.frames(tester);
      final card = find
          .ancestor(of: title.first, matching: find.byType(GlassCard))
          .first;
      expect(
        tester.getSize(card).width,
        closeTo(width > 1248 ? 1200 : width - 48, 0.1),
      );
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }

  for (final language in ['en', 'ar']) {
    testWidgets('first featured card fits 520 px at 1440x900 in $language', (
      tester,
    ) async {
      await helpers.pumpPage(
        tester,
        location: '/',
        width: 1440,
        language: language,
        reducedMotion: true,
        view: ProjectView.grid,
      );
      await showTiles(tester);
      final frame = find.byType(PhoneFrame, skipOffstage: false).first;
      await tester.ensureVisible(frame);
      await helpers.frames(tester);
      final card = find
          .ancestor(of: frame, matching: find.byType(GlassCard))
          .first;
      expect(tester.getSize(card).height, lessThanOrEqualTo(520));
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }
}
