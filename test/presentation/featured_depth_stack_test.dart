import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/models/project.dart';
import 'package:portfolio/core/project_view/project_view_controller.dart';
import 'package:portfolio/core/theme/app_colors.dart';
import 'package:portfolio/presentation/pages/classic_project_page.dart';
import 'package:portfolio/presentation/pages/home_page.dart';
import 'package:portfolio/presentation/sections/featured_projects.dart';
import 'package:portfolio/presentation/widgets/project_placeholder.dart';
import 'package:portfolio/presentation/widgets/project_poster.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_page_test.dart' as helpers;
import 'project_video_player_test.dart' show FakeVideoPlatform;

/// The featured projects, in the order the stack walks through them.
List<Project> featuredProjects() =>
    [...helpers.content.projects.where((p) => p.featured)]
      ..sort((a, b) => a.order.compareTo(b.order));

/// Brings the depth stack into the middle of the viewport.
Future<void> showStage(WidgetTester tester) async {
  final scroll = helpers.scrollOf(tester, HomePage);
  final stage = find.byKey(const ValueKey('featured-stage'));
  for (var i = 0; i < 30 && stage.evaluate().isEmpty; i++) {
    scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
    await tester.pump();
  }
  expect(stage, findsOneWidget);
  await Scrollable.ensureVisible(tester.element(stage), alignment: 0.5);
  await tester.pump();
  await helpers.frames(tester, 4);
}

Finder cardOf(String slug) => find.byKey(ValueKey('featured-card-$slug'));

Finder nextButton() => find.byKey(const ValueKey('featured-next-focus'));

Finder prevButton() => find.byKey(const ValueKey('featured-prev-focus'));

/// The matrix that turns a card that sits one step back, without rotation.
Matrix4 flatMatrix() => Matrix4.identity()
  ..setEntry(3, 2, 0.0012)
  ..rotateY(0)
  ..scaleByDouble(0.92, 0.92, 1, 1);

void expectMatrixClose(Matrix4 actual, Matrix4 expected) {
  for (var i = 0; i < 16; i++) {
    expect(actual.storage[i], closeTo(expected.storage[i], 0.0001));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    helpers.content = await const ContentRepository().load();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });
  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  for (final (width, language) in [
    for (final width in [375.0, 800.0, 1440.0])
      for (final language in ['en', 'ar']) (width, language),
  ]) {
    testWidgets(
      'the stack shows every featured project without overflow at $width px, $language',
      (tester) async {
        await helpers.pumpPage(
          tester,
          location: '/',
          view: ProjectView.stack,
          width: width,
          language: language,
          reducedMotion: true,
        );
        await showStage(tester);

        final stage = tester.getRect(
          find.byKey(const ValueKey('featured-stage')),
        );
        expect(stage.width, lessThanOrEqualTo(width));

        final projects = featuredProjects();
        expect(projects.length, 6);
        for (var i = 0; i < projects.length; i++) {
          expect(
            find.text('${(i + 1).toString().padLeft(2, '0')} / 06'),
            findsOneWidget,
          );
          // The project of this step sits in the centre of the stage.
          final active = cardOf(projects[i].slug);
          expect(active, findsOneWidget);
          expect(tester.getRect(active).center.dx, closeTo(stage.center.dx, 1));
          expect(tester.takeException(), isNull);
          await tester.tap(nextButton());
          await helpers.frames(tester, 16);
        }
        expect(tester.takeException(), isNull);
        await helpers.unmount(tester);
      },
    );
  }

  testWidgets('tapping next advances the counter and the active card', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
    );
    await showStage(tester);

    final stage = tester.getRect(find.byKey(const ValueKey('featured-stage')));
    final projects = featuredProjects();
    expect(find.text('01 / 06'), findsOneWidget);

    await tester.tap(nextButton());
    await helpers.frames(tester, 16);

    expect(find.text('02 / 06'), findsOneWidget);
    expect(
      tester.getRect(cardOf(projects[1].slug)).center.dx,
      closeTo(stage.center.dx, 1),
    );
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('reduced motion renders a flat stack with no float', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
      reducedMotion: true,
    );
    await showStage(tester);
    await helpers.frames(tester, 8);

    final projects = featuredProjects();
    // The neighbour is scaled but not turned in 3D.
    final matrix = tester
        .widget<Transform>(
          find
              .ancestor(
                of: cardOf(projects[1].slug),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform;
    expectMatrixClose(matrix, flatMatrix());

    // The focused card does not float.
    final before = tester.getRect(cardOf(projects[0].slug));
    await helpers.frames(tester, 12);
    final after = tester.getRect(cardOf(projects[0].slug));
    expect(after.top, closeTo(before.top, 0.01));
    expect(after.center.dy, closeTo(before.center.dy, 0.01));

    // Nothing keeps asking for frames.
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the projects without media render the designed fallback', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
      reducedMotion: true,
    );
    await showStage(tester);
    await helpers.frames(tester, 8);

    // The third project is in the fan at rest.
    expect(cardOf('new-courier-app'), findsOneWidget);
    // One step forward brings the fourth project into the fan.
    await tester.tap(nextButton());
    await helpers.frames(tester, 16);
    expect(cardOf('alkharj-business-guide'), findsOneWidget);

    // The fallback comes from the image error, not from a null cover.
    for (final slug in ['new-courier-app', 'alkharj-business-guide']) {
      final poster = tester.widget<ProjectPoster>(
        find
            .descendant(of: cardOf(slug), matching: find.byType(ProjectPoster))
            .first,
      );
      expect(poster.path, isNotNull);
      final image = tester.widget<Image>(
        find.descendant(of: cardOf(slug), matching: find.byType(Image)),
      );
      final standIn = image.errorBuilder!(
        tester.element(cardOf(slug)),
        Exception('missing cover'),
        null,
      );
      expect(standIn.key, ValueKey('featured-fallback-$slug'));
    }

    // The stack never shows the neutral placeholder.
    expect(
      find.descendant(
        of: find.byType(FeaturedProjectsSection),
        matching: find.byType(ProjectPlaceholder),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('arabic renders the stack mirrored with no overflow', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
      language: 'ar',
      reducedMotion: true,
    );
    await showStage(tester);

    final projects = featuredProjects();
    final first = tester.getRect(cardOf(projects[0].slug));
    final second = tester.getRect(cardOf(projects[1].slug));
    // In Arabic the next project comes from the left.
    expect(second.center.dx, lessThan(first.center.dx));
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('focus reaches the chevrons and the dots with a mint ring', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
    );
    await showStage(tester);

    // The previous chevron takes the focus and draws a mint ring.
    final chevron = tester.widget<Focus>(prevButton()).focusNode!;
    chevron.requestFocus();
    await tester.pump();
    final ring =
        tester
                .widget<AnimatedContainer>(
                  find.descendant(
                    of: prevButton(),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration
            as BoxDecoration;
    final border = ring.border! as Border;
    expect(border.top.color, AppPalette.light.accentInk);
    expect(border.top.width, 2);

    // The dots are focusable on a desktop and ring the focused one.
    final dot = tester
        .widget<Focus>(find.byKey(const ValueKey('featured-dot-focus-1')))
        .focusNode!;
    dot.requestFocus();
    await tester.pump();
    final dotRing =
        tester
                .widget<DecoratedBox>(
                  find.byKey(const ValueKey('featured-dot-ring-1')),
                )
                .decoration
            as BoxDecoration;
    expect((dotRing.border! as Border).top.color, AppPalette.light.accentInk);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('on a phone the dots are decorative and out of reach', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 375,
      reducedMotion: true,
    );
    await showStage(tester);

    // Six dots, but no focus targets and no semantics for them.
    for (var i = 0; i < 6; i++) {
      expect(find.byKey(ValueKey('featured-dot-$i')), findsOneWidget);
      expect(find.byKey(ValueKey('featured-dot-focus-$i')), findsNothing);
    }
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the active card is painted above its neighbours', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
    );
    await showStage(tester);

    final projects = featuredProjects();
    final active = tester.getRect(cardOf(projects[0].slug));
    // The right half of the focused card sits on top of the next one.
    await tester.tapAt(Offset(active.right - 12, active.center.dy));
    await helpers.frames(tester, 16);

    expect(
      tester.widget<ClassicProjectPage>(find.byType(ClassicProjectPage)).slug,
      projects[0].slug,
    );
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the stack really animates between two positions', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
    );
    await showStage(tester);

    final projects = featuredProjects();
    final moving = cardOf(projects[1].slug);
    final before = tester.getRect(moving).center.dx;

    await tester.tap(nextButton());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final during = tester.getRect(moving).center.dx;
    await helpers.frames(tester, 16);
    final after = tester.getRect(moving).center.dx;

    // Halfway through the card is between the two places, not in one of them.
    expect(during, lessThan(before));
    expect(during, greaterThan(after));
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('next from the last project moves one step forward', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
    );
    await showStage(tester);

    final projects = featuredProjects();
    // Walk to the last project.
    for (var i = 0; i < projects.length - 1; i++) {
      await tester.tap(nextButton());
      await helpers.frames(tester, 16);
    }
    expect(find.text('06 / 06'), findsOneWidget);

    // One more step brings the first project back from the side, not from
    // the far end of the stack.
    await tester.tap(nextButton());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final stage = tester.getRect(find.byKey(const ValueKey('featured-stage')));
    final first = tester.getRect(cardOf(projects[0].slug)).center.dx;
    expect(first, greaterThan(stage.center.dx));
    expect(first - stage.center.dx, lessThan(230));

    await helpers.frames(tester, 16);
    expect(find.text('01 / 06'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('a side card comes to the centre when it is tapped', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
    );
    await showStage(tester);

    final projects = featuredProjects();
    final stage = tester.getRect(find.byKey(const ValueKey('featured-stage')));
    final side = tester.getRect(cardOf(projects[1].slug));
    // The side card sits outside the focused one, so its own edge is free.
    await tester.tapAt(Offset(side.right - 20, side.center.dy));
    await helpers.frames(tester, 16);

    expect(find.text('02 / 06'), findsOneWidget);
    expect(
      tester.getRect(cardOf(projects[1].slug)).center.dx,
      closeTo(stage.center.dx, 1),
    );
    // The project was not opened.
    expect(find.byType(ClassicProjectPage), findsNothing);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the counter and the dots follow the selected project', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.stack,
      width: 1440,
    );
    await showStage(tester);

    final semantics = tester.ensureSemantics();
    await tester.tap(find.byKey(const ValueKey('featured-dot-focus-3')));
    await helpers.frames(tester, 16);
    expect(find.text('04 / 06'), findsOneWidget);
    expect(find.bySemanticsLabel('Project 4 of 6'), findsOneWidget);
    expect(
      find.bySemanticsLabel(featuredProjects()[3].title.of(const Locale('en'))),
      findsWidgets,
    );
    semantics.dispose();
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the stage never leaves the viewport width', (tester) async {
    for (final width in [320.0, 375.0, 600.0, 1024.0, 1440.0]) {
      await helpers.pumpPage(
        tester,
        location: '/',
        view: ProjectView.stack,
        width: width,
        reducedMotion: true,
      );
      await showStage(tester);
      final stage = tester.getRect(
        find.byKey(const ValueKey('featured-stage')),
      );
      expect(stage.width, lessThanOrEqualTo(width));
      expect(stage.left, greaterThanOrEqualTo(0));
      expect(stage.right, lessThanOrEqualTo(width));
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    }
  });

  for (final width in [375.0, 800.0, 1440.0]) {
    testWidgets('the depth stack centres the active card at $width', (
      tester,
    ) async {
      await helpers.pumpPage(
        tester,
        location: '/',
        width: width,
        reducedMotion: true,
        view: ProjectView.stack,
      );
      // Scroll the stage into view.
      final stage = find.byKey(const ValueKey('featured-stage'));
      for (var i = 0; i < 40 && stage.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pump();
      }
      await helpers.frames(tester);
      expect(stage, findsOneWidget);

      // The counter reads 01 / 06.
      expect(find.text('01 / 06'), findsOneWidget);

      // The focused card sits in the centre of the stage.
      final stageRect = tester.getRect(stage);
      final active = find.byKey(const ValueKey('featured-card-egypt-abroad'));
      expect(active, findsOneWidget);
      expect(tester.getRect(active).center.dx, closeTo(stageRect.center.dx, 1));

      // The stage fits the viewport.
      expect(stageRect.width, lessThanOrEqualTo(width));
      expect(stageRect.left, greaterThanOrEqualTo(0));
      expect(stageRect.right, lessThanOrEqualTo(width));
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }

  for (final arabic in [false, true]) {
    testWidgets(
      'the featured projects fan out${arabic ? ', mirrored in Arabic' : ''}',
      (tester) async {
        await helpers.pumpPage(
          tester,
          location: '/',
          language: arabic ? 'ar' : 'en',
          view: ProjectView.stack,
        );
        // Scroll the depth stack into view.
        final stage = find.byKey(const ValueKey('featured-stage'));
        for (var i = 0; i < 40 && stage.evaluate().isEmpty; i++) {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -500),
          );
          await helpers.frames(tester, 2);
        }
        await tester.ensureVisible(stage);
        await helpers.frames(tester);
        expect(stage, findsOneWidget);

        final first = find.byKey(const ValueKey('featured-card-egypt-abroad'));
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
        expect(tester.takeException(), isNull);
        await helpers.unmount(tester);
      },
    );
  }

  for (final language in ['en', 'ar']) {
    testWidgets('the featured card fits 1440x900 in $language', (tester) async {
      await helpers.pumpPage(
        tester,
        location: '/',
        width: 1440,
        language: language,
        reducedMotion: true,
        view: ProjectView.stack,
      );
      // Scroll the depth stack into view.
      final stage = find.byKey(const ValueKey('featured-stage'));
      for (var i = 0; i < 40 && stage.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
        await tester.pump();
      }
      await helpers.frames(tester);
      expect(stage, findsOneWidget);

      // The focused card is the one that faces the viewer.
      final card = find.byKey(const ValueKey('featured-card-egypt-abroad'));
      expect(card, findsOneWidget);
      expect(tester.getSize(card).width, closeTo(312, 0.1));
      expect(tester.getSize(card).height, closeTo(356, 0.1));

      // The whole stage fits the viewport height.
      expect(tester.getSize(stage).height, lessThanOrEqualTo(900));
      expect(tester.getSize(stage).width, lessThanOrEqualTo(1440));
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }
}
