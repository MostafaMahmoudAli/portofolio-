import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/presentation/sections/featured_projects.dart';
import 'package:portfolio/presentation/widgets/device_capture.dart';
import 'package:portfolio/presentation/widgets/glass_card.dart';
import 'package:portfolio/presentation/widgets/phone_frame.dart';
import 'package:portfolio/presentation/widgets/lazy_project_cover.dart';
import 'package:portfolio/presentation/widgets/project_poster.dart';
import 'package:portfolio/presentation/widgets/project_placeholder.dart';
import 'package:portfolio/presentation/widgets/project_video_player.dart';
import 'package:portfolio/presentation/widgets/project_walkthrough.dart';
import 'package:portfolio/presentation/widgets/tech_chip.dart';
import 'package:portfolio/presentation/pages/project_page.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_page_test.dart' as helpers;
import 'project_video_player_test.dart' show FakeVideoPlatform, imageUrl;

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  helpers.content = await const ContentRepository().load();
  setUp(() {
    VideoPlayerPlatform.instance = FakeVideoPlatform();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  // The featured projects, in the order the wall stacks them.
  final wall = [
    for (final project in helpers.content.projects)
      if (project.featured) project,
  ]..sort((a, b) => a.order.compareTo(b.order));

  /// Scrolls the landing page until the band for [slug] is built.
  Future<void> scrollToBand(WidgetTester tester, String slug) async {
    final band = find.byKey(ValueKey('gallery-band-$slug'));
    for (var i = 0; i < 40 && band.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.pump();
    }
    await helpers.frames(tester);
  }

  for (final width in [375.0, 800.0, 1440.0]) {
    testWidgets('the gallery band fills the content width at $width', (
      tester,
    ) async {
      await helpers.pumpPage(
        tester,
        location: '/',
        width: width,
        reducedMotion: true,
      );
      // The band's title shows twice (wall label and capture fallback), which
      // scrollUntilVisible rejects.
      final title = find.descendant(
        of: find.byType(FeaturedProjectsSection),
        matching: find.text('Daily Tasks'),
      );
      for (var i = 0; i < 40 && title.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pump();
      }
      await helpers.frames(tester);
      final band = find.byKey(const ValueKey('gallery-band-daily-tasks'));
      expect(band, findsOneWidget);
      expect(
        tester.getSize(band).width,
        closeTo(width > 1248 ? 1200 : width - 48, 0.1),
      );
      // The wall is a stack of bands, not a grid of glass cards.
      expect(
        find.ancestor(of: band, matching: find.byType(GlassCard)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });

    testWidgets('the project page shows a staged device capture at $width', (
      tester,
    ) async {
      await helpers.pumpPage(
        tester,
        location: '/projects/daily-tasks',
        width: width,
        reducedMotion: true,
      );
      // The stage holds one portrait capture inside a slim device bezel.
      expect(find.byType(DeviceCapture), findsOneWidget);
      expect(
        tester
            .widgetList<PhoneFrame>(find.byType(PhoneFrame))
            .every((frame) => frame.staged),
        isTrue,
      );
      final capture = tester.getSize(find.byType(DeviceCapture));
      expect(capture.height, greaterThan(capture.width));
      // The recording lives in the walkthrough panel, not in a wide frame.
      await tester.scrollUntilVisible(
        find.byType(ProjectWalkthrough),
        500,
        scrollable: find.byType(Scrollable).first,
      );
      await helpers.frames(tester);
      expect(find.byType(ProjectWalkthrough), findsOneWidget);
      expect(find.byType(ProjectVideoPlayer), findsOneWidget);
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }

  testWidgets('the depth gallery stacks one band per featured project', (
    tester,
  ) async {
    await helpers.pumpPage(tester, location: '/', reducedMotion: true);
    expect(wall, isNotEmpty);

    for (var i = 0; i < wall.length; i++) {
      final project = wall[i];
      await scrollToBand(tester, project.slug);
      final band = find.byKey(ValueKey('gallery-band-${project.slug}'));
      expect(band, findsOneWidget);

      // The wall label reads like a museum label: index, title, subtitle,
      // summary, tech chips and status.
      final index = find.descendant(
        of: band,
        matching: find.text('${i + 1}'.padLeft(2, '0')),
      );
      expect(index, findsOneWidget);
      // The label is the padded column beside the plate.
      final label = find
          .ancestor(of: index, matching: find.byType(Padding))
          .first;
      expect(
        find.descendant(of: label, matching: find.text(project.title.en)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: label,
          matching: find.text(project.subtitle.en),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: label,
          matching: find.text(project.summary.en),
        ),
        findsOneWidget,
      );
      if (project.status case final status?) {
        expect(
          find.descendant(
            of: label,
            matching: find.text(status.en.toUpperCase()),
          ),
          findsOneWidget,
        );
      }

      // At most four chips are shown; the rest collapse into a "+N" chip.
      final chips = find.descendant(of: label, matching: find.byType(TechChip));
      expect(
        chips,
        findsNWidgets(project.tech.length > 4 ? 5 : project.tech.length),
      );
      for (final tech in project.tech.take(4)) {
        expect(
          find.descendant(of: label, matching: find.text(tech)),
          findsOneWidget,
        );
      }
      if (project.tech.length > 4) {
        expect(
          find.descendant(
            of: label,
            matching: find.text('+${project.tech.length - 4}'),
          ),
          findsOneWidget,
        );
      }

      // The band's margin alternates: even bands keep it on the end side,
      // odd bands on the start side.
      final margin = tester
          .widget<Padding>(label)
          .padding
          .resolve(TextDirection.ltr);
      if (i.isEven) {
        expect(margin.right, 48);
        expect(margin.left, 0);
      } else {
        expect(margin.left, 48);
        expect(margin.right, 0);
      }
    }
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the featured wall never loads a recording', (tester) async {
    await helpers.pumpPage(tester, location: '/', reducedMotion: true);
    await scrollToBand(tester, wall.first.slug);
    final section = find.byType(FeaturedProjectsSection);
    expect(section, findsOneWidget);
    expect(
      find.descendant(of: section, matching: find.byType(ProjectVideoPlayer)),
      findsNothing,
    );
    expect(
      find.descendant(of: section, matching: find.byType(DeviceCapture)),
      findsWidgets,
    );
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets(
    'non-featured title and thumbnail open the project with keyboard focus',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await helpers.pumpPage(tester, location: '/', reducedMotion: true);
      final target = find.byKey(const ValueKey('more-open-rick-and-morty-app'));
      await tester.scrollUntilVisible(target, 500);
      await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
      await helpers.frames(tester);
      expect(
        find.bySemanticsLabel('View project: Rick & Morty App'),
        findsOneWidget,
      );
      final ink = tester.widget<InkWell>(target);
      ink.onFocusChange!(true);
      await tester.pump();
      final ring = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('more-focus-rick-and-morty-app')),
      );
      expect(
        (ring.decoration as BoxDecoration).border!.top.color,
        isNot(Colors.transparent),
      );
      Focus.of(
        tester.element(
          find.descendant(of: target, matching: find.byType(Text)).first,
        ),
      ).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await helpers.frames(tester, 16);
      expect(
        tester.widget<ProjectPage>(find.byType(ProjectPage)).slug,
        'rick-and-morty-app',
      );
      semantics.dispose();
      await helpers.unmount(tester);
    },
  );

  testWidgets(
    'cover request starts only when visible and preserves tinted fallback',
    (tester) async {
      await helpers.pumpPage(tester, location: '/', reducedMotion: true);
      // The cover is off screen, so its image is not requested yet.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              (imageUrl(w) ?? '').endsWith('/rick-and-morty-app/cover.jpg'),
        ),
        findsNothing,
      );
      final cover = find.byWidgetPredicate(
        (w) =>
            w is LazyProjectCover &&
            w.path == 'media/rick-and-morty-app/cover.jpg',
        skipOffstage: false,
      );
      await tester.scrollUntilVisible(cover, 500);
      // The landing page's slivers grow as they build, so settle the scroll at
      // the end of the page before measuring the cover.
      final scroll = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      for (var i = 0; i < 8; i++) {
        scroll.jumpTo(scroll.maxScrollExtent);
        await helpers.frames(tester, 2);
      }
      expect(cover, findsOneWidget);
      // Bring the cover into the viewport: only then is the image requested.
      scroll.jumpTo(scroll.pixels + tester.getTopLeft(cover).dy - 400);
      await helpers.frames(tester, 16);
      final poster = find.descendant(
        of: cover,
        matching: find.byType(ProjectPoster),
      );
      expect(poster, findsOneWidget);
      final image = tester.widget<Image>(
        find.descendant(of: cover, matching: find.byType(Image)),
      );
      // The poster decodes at the size it is drawn at, so the provider is a
      // resized network image rather than a plain one.
      expect(image.image, isA<ResizeImage>());
      final network = (image.image as ResizeImage).imageProvider as NetworkImage;
      expect(
        network.url,
        Uri.base.resolve('media/rick-and-morty-app/cover.jpg').toString(),
      );
      final context = tester.element(poster);
      const decoded = SizedBox(key: ValueKey('decoded-cover'));
      expect(image.frameBuilder!(context, decoded, 0, true), same(decoded));
      final fallback =
          image.errorBuilder!(context, Exception('missing cover'), null)
              as ProjectPlaceholder;
      expect(
        fallback.accent,
        helpers.content.projects
            .singleWhere((p) => p.slug == 'rick-and-morty-app')
            .accentColor,
      );
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    },
  );
}
