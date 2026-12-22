import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/data/content.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/models/project_videos.dart';
import 'package:portfolio/core/project_view/project_view_controller.dart';
import 'package:portfolio/core/theme/app_colors.dart';
import 'package:portfolio/presentation/pages/classic_project_page.dart';
import 'package:portfolio/presentation/pages/home_page.dart';
import 'package:portfolio/presentation/widgets/contact_band.dart';
import 'package:portfolio/presentation/widgets/landscape_project_frame.dart';
import 'package:portfolio/presentation/widgets/phone_frame.dart';
import 'package:portfolio/presentation/widgets/project_media_frame.dart';
import 'package:portfolio/presentation/widgets/project_platform_gallery.dart';
import 'package:portfolio/presentation/widgets/project_placeholder.dart';
import 'package:portfolio/presentation/widgets/project_poster.dart';
import 'package:portfolio/presentation/widgets/project_video_player.dart';
import 'package:portfolio/presentation/widgets/store_badges.dart';
import 'package:portfolio/presentation/widgets/video_platform_picker.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_page_test.dart' as helpers;
import 'project_video_player_test.dart' show FakeVideoPlatform;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    helpers.content = await const ContentRepository().load();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });
  setUp(() {
    helpers.platform = FakeVideoPlatform();
    VideoPlayerPlatform.instance = helpers.platform;
  });

  for (final language in ['en', 'ar']) {
    testWidgets('Milan demo stays Android with no duplicate Hero ($language)', (
      tester,
    ) async {
      await helpers.pumpPage(
        tester,
        location: '/projects/egypt-consulate-apps',
        language: language,
        width: 390,
        view: ProjectView.grid,
      );
      final extraFinder = find.byWidgetPredicate(
        (widget) =>
            widget is ProjectMediaFrame &&
            widget.video.src == 'media/egypt-consulate-apps/milan-android.mp4',
      );
      final scroll = helpers.scrollOf(tester, ClassicProjectPage);
      for (var i = 0; i < 20 && extraFinder.evaluate().isEmpty; i++) {
        scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
        await helpers.frames(tester, 2);
      }
      await Scrollable.ensureVisible(
        tester.element(extraFinder),
        alignment: 0.5,
      );
      await helpers.frames(tester);
      final extra = tester.widget<ProjectMediaFrame>(extraFinder);
      expect(extra.platform, VideoPlatform.android);
      expect(extra.hero, isFalse);
      expect(
        find.descendant(of: extraFinder, matching: find.byType(Hero)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }

  for (final cover in [null, 'media/custom/alternate.jpg']) {
    testWidgets(
      'videoless featured project uses a wide cover frame for $cover',
      (tester) async {
        final project = helpers.testProject(0, cover: cover);
        await helpers.pumpPage(
          tester,
          location: '/projects/${project.slug}',
          data: Content(profile: helpers.content.profile, projects: [project]),
          view: ProjectView.grid,
        );
        expect(find.byType(LandscapeProjectFrame), findsOneWidget);
        expect(
          tester.widget<ProjectPoster>(find.byType(ProjectPoster)).path,
          cover,
        );
        await helpers.unmount(tester);
      },
    );
  }

  testWidgets(
    'poster and player share viewport bounds and neutral placeholder',
    (tester) async {
      helpers.platform.failCreate = true;
      final project = helpers.testProject(1);
      await helpers.pumpPage(
        tester,
        location: '/projects/${project.slug}',
        data: Content(profile: helpers.content.profile, projects: [project]),
        view: ProjectView.grid,
      );
      await tester.ensureVisible(find.byType(ProjectPlatformGallery));
      await helpers.frames(tester);
      final media = find.byType(ProjectMediaFrame);
      final poster = find.descendant(
        of: media,
        matching: find.byType(ProjectPoster),
      );
      final player = find.descendant(
        of: media,
        matching: find.byType(ProjectVideoPlayer),
      );
      expect(tester.getRect(poster), tester.getRect(player));
      final placeholders = tester.widgetList<ProjectPlaceholder>(
        find.descendant(of: media, matching: find.byType(ProjectPlaceholder)),
      );
      // A failed video shows the shared player's error card, not a second
      // placeholder.
      expect(placeholders.length, 1);
      for (final element
          in find
              .descendant(of: media, matching: find.byType(ProjectPlaceholder))
              .evaluate()) {
        final decoration =
            tester
                    .widget<Container>(
                      find
                          .descendant(
                            of: find.byWidget(element.widget),
                            matching: find.byType(Container),
                          )
                          .first,
                    )
                    .decoration!
                as BoxDecoration;
        expect(
          decoration.color,
          Color.alphaBlend(
            AppPalette.light.accentInk.withValues(alpha: 0.08),
            AppPalette.light.background,
          ),
        );
        expect(
          (decoration.border! as Border).top.color,
          AppPalette.light.accentInk.withValues(alpha: 0.30),
        );
      }
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    },
  );

  testWidgets('video controls still take clicks after the page scrolls', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/projects/daily-tasks',
      view: ProjectView.grid,
    );
    // Far enough that the pinned controls leave the column's first position.
    helpers.scrollOf(tester, ClassicProjectPage).jumpTo(400);
    await helpers.frames(tester);
    await tester.tap(find.byTooltip('Pause video'), warnIfMissed: false);
    await helpers.frames(tester);
    expect(helpers.platform.calls.last, 'pause');
    await helpers.unmount(tester);
  });

  testWidgets('gallery keeps selection when crossing the phone breakpoint', (
    tester,
  ) async {
    final project = helpers.testProject(2);
    await helpers.pumpPage(
      tester,
      location: '/projects/${project.slug}',
      width: 375,
      data: Content(profile: helpers.content.profile, projects: [project]),
      view: ProjectView.grid,
    );
    final picker = find.byType(VideoPlatformPicker);
    await tester.ensureVisible(picker);
    await helpers.frames(tester);
    tester.widget<VideoPlatformPicker>(picker).onChanged(VideoPlatform.android);
    await helpers.frames(tester);
    tester.view.physicalSize = const Size(1440, 900);
    await helpers.frames(tester);
    expect(find.text('Caption 0'), findsNothing);
    expect(find.text('Caption 1'), findsOneWidget);
    tester.view.physicalSize = const Size(375, 900);
    await helpers.frames(tester);
    expect(find.text('Caption 1'), findsOneWidget);
    expect(
      tester.widget<VideoPlatformPicker>(picker).selected,
      VideoPlatform.android,
    );
    await helpers.unmount(tester);
  });

  testWidgets('previous and next follow order and wrap at both ends', (
    tester,
  ) async {
    final sorted = [...helpers.content.projects]
      ..sort((a, b) => a.order.compareTo(b.order));
    await helpers.pumpPage(
      tester,
      location: '/projects/${sorted.first.slug}',
      view: ProjectView.grid,
    );
    await helpers.bottom(tester, page: ClassicProjectPage);
    await tester.tap(find.byKey(const ValueKey('previous-project')));
    await helpers.frames(tester);
    expect(
      tester.widget<ClassicProjectPage>(find.byType(ClassicProjectPage)).slug,
      sorted.last.slug,
    );
    await helpers.bottom(tester, page: ClassicProjectPage);
    await tester.tap(find.byKey(const ValueKey('next-project')));
    await helpers.frames(tester);
    expect(
      tester.widget<ClassicProjectPage>(find.byType(ClassicProjectPage)).slug,
      sorted.first.slug,
    );
    for (final project in sorted.skip(1)) {
      await helpers.bottom(tester, page: ClassicProjectPage);
      await tester.tap(find.byKey(const ValueKey('next-project')));
      await helpers.frames(tester);
      expect(
        tester.widget<ClassicProjectPage>(find.byType(ClassicProjectPage)).slug,
        project.slug,
      );
    }
    await helpers.bottom(tester, page: ClassicProjectPage);
    await tester.tap(find.byKey(const ValueKey('previous-project')));
    await helpers.frames(tester);
    expect(
      tester.widget<ClassicProjectPage>(find.byType(ClassicProjectPage)).slug,
      sorted[sorted.length - 2].slug,
    );
    await helpers.unmount(tester);
  });

  testWidgets(
    'card and gallery share a static Hero; flight creates no controller',
    (tester) async {
      // The depth stack is the landing page here: its card carries the Hero
      // and shows poster stills only, so the flight cannot own a player.
      final router = await helpers.pumpPage(
        tester,
        location: '/',
        view: ProjectView.stack,
      );
      final scroll = helpers.scrollOf(tester, HomePage);
      // Bring the depth stack into view.
      final stage = find.byKey(const ValueKey('featured-stage'));
      for (var i = 0; i < 25 && stage.evaluate().isEmpty; i++) {
        scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
        await helpers.frames(tester, 2);
      }
      expect(stage, findsOneWidget);
      await Scrollable.ensureVisible(tester.element(stage), alignment: 0.5);
      await helpers.frames(tester, 4);
      // Only the focused card carries a Hero, so remix has to come forward.
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(const ValueKey('featured-next-focus')));
        await helpers.frames(tester, 16);
      }
      expect(helpers.heroFor('remix'), findsOneWidget);
      await tester.ensureVisible(helpers.heroFor('remix'));
      await helpers.frames(tester, 14);
      // video_player completes disposal on a real-time tick.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      expect(
        find.ancestor(
          of: helpers.heroFor('remix'),
          matching: find.byKey(const ValueKey('featured-card-remix')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: helpers.heroFor('remix'),
          matching: find.byType(ProjectVideoPlayer),
        ),
        findsNothing,
      );
      final created = helpers.platform.created;
      router.go('/projects/remix');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(helpers.platform.created, created);
      // A static poster is in the overlay while both routes are transitioning.
      expect(
        find.byElementPredicate(
          (element) =>
              element.widget is ProjectPoster &&
              element.findAncestorWidgetOfExactType<HomePage>() == null &&
              element.findAncestorWidgetOfExactType<ClassicProjectPage>() ==
                  null,
        ),
        findsOneWidget,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      expect(helpers.platform.live.length, lessThanOrEqualTo(2));
      await helpers.frames(tester);
      expect(helpers.heroFor('remix'), findsOneWidget);
      expect(
        find.ancestor(
          of: helpers.heroFor('remix'),
          matching: find.byType(ProjectPlatformGallery),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: helpers.heroFor('remix'),
          matching: find.byType(ProjectVideoPlayer),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    },
  );

  testWidgets('reduced motion has zero-duration routes and no Hero', (
    tester,
  ) async {
    final router = await helpers.pumpPage(
      tester,
      location: '/',
      reducedMotion: true,
      view: ProjectView.grid,
    );
    router.go('/projects/remix');
    await tester.pump();
    await tester.pump();
    final route = ModalRoute.of(
      tester.element(find.byType(ClassicProjectPage)),
    )!;
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
    expect(find.byType(HomePage), findsNothing);
    expect(helpers.heroFor('remix'), findsNothing);
    await helpers.unmount(tester);
  });

  for (final width in [375.0, 768.0, 1440.0]) {
    for (final count in [1, 2]) {
      testWidgets('gallery with $count videos at $width px', (tester) async {
        final project = helpers.testProject(count);
        await helpers.pumpPage(
          tester,
          location: '/projects/${project.slug}',
          width: width,
          data: Content(profile: helpers.content.profile, projects: [project]),
          view: ProjectView.grid,
        );
        await tester.ensureVisible(find.byType(ProjectPlatformGallery));
        await helpers.frames(tester);
        final single = width < 600 || width > 1024;
        final controls = find.byType(VideoPlatformPicker);
        expect(controls, count == 2 && single ? findsOneWidget : findsNothing);
        expect(find.text('Caption 0'), findsOneWidget);
        if (count == 2) {
          if (single) {
            await tester.ensureVisible(controls);
            await helpers.frames(tester);
            tester
                .widget<VideoPlatformPicker>(controls)
                .onChanged(VideoPlatform.android);
          }
          await helpers.frames(tester);
          expect(find.text('Caption 1'), findsOneWidget);
          expect(helpers.platform.live.length, lessThanOrEqualTo(2));
        }
        expect(tester.takeException(), isNull);
        await helpers.unmount(tester);
      });
    }
    for (final language in ['en', 'ar']) {
      for (final slug in ['remix', 'egypt-consulate-apps', 'daily-tasks']) {
        testWidgets('$slug fits $width px in $language throughout scroll', (
          tester,
        ) async {
          await helpers.pumpPage(
            tester,
            location: '/projects/$slug',
            width: width,
            language: language,
            view: ProjectView.grid,
          );
          expect(find.byType(ClassicProjectPage), findsOneWidget);
          expect(
            Directionality.of(tester.element(find.byType(ClassicProjectPage))),
            language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          final scroll = helpers.scrollOf(tester, ClassicProjectPage);
          for (var y = 0.0; y < scroll.maxScrollExtent + 500; y += 400) {
            scroll.jumpTo(y.clamp(0, scroll.maxScrollExtent));
            await helpers.frames(tester, 3);
            expect(tester.takeException(), isNull, reason: 'offset $y');
          }
          await helpers.unmount(tester);
        });
      }
    }
  }

  testWidgets('desktop media pins beside facts and omits repeated summary', (
    tester,
  ) async {
    final project = helpers.content.projects.singleWhere(
      (p) => p.slug == 'egypt-consulate-apps',
    );
    await helpers.pumpPage(
      tester,
      location: '/projects/${project.slug}',
      reducedMotion: true,
      view: ProjectView.grid,
    );
    expect(find.text(project.summary.en), findsNothing);
    expect(find.byKey(const ValueKey('project-quick-facts')), findsOneWidget);
    final gallery = find.byType(ProjectPlatformGallery);
    final scroll = helpers.scrollOf(tester, ClassicProjectPage);
    scroll.jumpTo(160);
    await helpers.frames(tester);
    final top = tester.getTopLeft(gallery).dy;
    scroll.jumpTo(190);
    await helpers.frames(tester);
    expect(tester.getTopLeft(gallery).dy, closeTo(top, 1));
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  for (final width in [375.0, 800.0, 1440.0]) {
    testWidgets('daily tasks page uses a phone frame at $width', (
      tester,
    ) async {
      await helpers.pumpPage(
        tester,
        location: '/projects/daily-tasks',
        width: width,
        reducedMotion: true,
        view: ProjectView.grid,
      );
      expect(find.byType(PhoneFrame), findsWidgets);
      expect(find.byType(LandscapeProjectFrame), findsNothing);
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }

  for (final language in ['en', 'ar']) {
    for (final location in ['/projects/egypt-consulate-apps']) {
      testWidgets(
        'city labels and badge pairs share each phone row on $location in $language',
        (tester) async {
          await helpers.pumpPage(
            tester,
            location: location,
            width: 375,
            language: language,
            reducedMotion: true,
            view: ProjectView.grid,
          );
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('store-city-Kuwait')),
            500,
            scrollable: find.byType(Scrollable).first,
          );
          await helpers.frames(tester);
          for (final city in ['Kuwait', 'Riyadh', 'Jeddah', 'Milan']) {
            final row = find.byKey(ValueKey('store-city-$city'));
            final badges = find.descendant(
              of: row,
              matching: find.byType(StoreBadge),
            );
            expect(badges, findsNWidgets(2));
            expect(
              tester.getTopLeft(badges.first).dy,
              closeTo(tester.getTopLeft(badges.last).dy, 0.1),
            );
            expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
          }
          expect(find.byType(ClassicProjectPage), findsOneWidget);
          expect(tester.takeException(), isNull);
          await helpers.unmount(tester);
        },
      );
    }
  }

  testWidgets('every project ends with the shared contact band', (
    tester,
  ) async {
    for (final project in helpers.content.projects) {
      await helpers.pumpPage(
        tester,
        location: '/projects/${project.slug}',
        width: 375,
        reducedMotion: true,
        view: ProjectView.grid,
      );
      await helpers.bottom(tester, page: ClassicProjectPage);
      expect(find.byType(ContactBand), findsOneWidget);
      expect(tester.getSize(find.byType(ContactBand)).width, 375 - 48);
      expect(find.text(helpers.content.profile.phone!), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ContactBand),
          matching: find.widgetWithText(OutlinedButton, 'WhatsApp'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    }
  });
}
