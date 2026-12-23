import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/app_scope.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/project_view/project_view_controller.dart';
import 'package:portfolio/l10n/app_localizations.dart';
import 'package:portfolio/presentation/pages/home_page.dart';
import 'package:portfolio/presentation/sections/featured/depth_stack.dart';
import 'package:portfolio/presentation/sections/featured/project_grid.dart';
import 'package:portfolio/presentation/sections/featured_projects.dart';
import 'package:portfolio/presentation/widgets/project_video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_page_test.dart' as helpers;
import 'project_video_player_test.dart' show FakeVideoPlatform;

/// Scrolls the Featured Projects header into view.
///
/// The section is a sliver, so nothing of it is built until the scroll
/// reaches it.
Future<void> showFeatured(WidgetTester tester) async {
  final scroll = helpers.scrollOf(tester, HomePage);
  final l10n = AppLocalizations.of(tester.element(find.byType(HomePage)));
  final title = find.text(l10n.featuredProjects, skipOffstage: false);
  for (var i = 0; i < 30 && title.evaluate().isEmpty; i++) {
    scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
    await tester.pump();
  }
  expect(title, findsOneWidget);
  await Scrollable.ensureVisible(tester.element(title), alignment: 0);
  await helpers.frames(tester, 4);
  // The nav bar is 72 px tall and sits over the content, so a header parked
  // at the very top cannot be tapped. Leave that much room above it.
  final position = helpers.scrollOf(tester, HomePage);
  position.jumpTo(
    (position.pixels - 72).clamp(0.0, position.maxScrollExtent),
  );
  await helpers.frames(tester, 2);
}

ProjectViewController controllerOf(WidgetTester tester) =>
    AppScope.of(tester.element(find.byType(HomePage))).projectView;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    helpers.content = await const ContentRepository().load();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });
  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  testWidgets('the button sits in the section header', (tester) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.grid,
      reducedMotion: true,
    );
    await showFeatured(tester);

    expect(
      find.descendant(
        of: find.byType(FeaturedProjectsSection),
        matching: find.byKey(const ValueKey('project-view-button')),
      ),
      findsOneWidget,
    );
    await helpers.unmount(tester);
  });

  testWidgets('the button shares the title row on a wide screen', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      width: 1440,
      view: ProjectView.grid,
      reducedMotion: true,
    );
    await showFeatured(tester);

    final l10n = AppLocalizations.of(tester.element(find.byType(HomePage)));
    final title = find.text(l10n.featuredProjects);
    final button = find.byKey(const ValueKey('project-view-button'));

    final titleRect = tester.getRect(title);
    final buttonRect = tester.getRect(button);

    // The button keeps the title's row instead of dropping under it.
    expect(buttonRect.top, lessThan(titleRect.bottom));
    expect(buttonRect.bottom, greaterThan(titleRect.top));

    // And it sits at the far end of that row.
    final header = find.ancestor(of: button, matching: find.byType(Wrap)).first;
    expect(buttonRect.right, closeTo(tester.getRect(header).right, 1));

    await helpers.unmount(tester);
  });

  testWidgets('the button drops below the title on a phone', (tester) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      width: 375,
      view: ProjectView.grid,
      reducedMotion: true,
    );
    await showFeatured(tester);

    final l10n = AppLocalizations.of(tester.element(find.byType(HomePage)));
    final title = find.text(l10n.featuredProjects);
    final button = find.byKey(const ValueKey('project-view-button'));

    expect(
      tester.getRect(button).top,
      greaterThanOrEqualTo(tester.getRect(title).bottom),
    );
    await helpers.unmount(tester);
  });

  testWidgets('the menu marks the current view', (tester) async {
    final handle = tester.ensureSemantics();
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.grid,
      reducedMotion: true,
    );
    await showFeatured(tester);

    await tester.tap(find.byKey(const ValueKey('project-view-button')));
    await helpers.frames(tester, 4);

    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('project-view-grid')),
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('project-view-grid')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('project-view-wall')))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );
    handle.dispose();
    await helpers.unmount(tester);
  });

  testWidgets('choosing a view swaps the display and saves it', (tester) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.grid,
      reducedMotion: true,
    );
    await showFeatured(tester);

    await tester.tap(find.byKey(const ValueKey('project-view-button')));
    await helpers.frames(tester, 4);
    await tester.tap(find.byKey(const ValueKey('project-view-stack')));
    await helpers.frames(tester, 6);

    expect(find.byType(DepthStackView), findsOneWidget);
    expect(find.byType(ProjectGridView), findsNothing);
    expect(controllerOf(tester).value, ProjectView.stack);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('projectView'), 'stack');

    // The menu is closed after the choice.
    expect(find.byKey(const ValueKey('project-view-stack')), findsNothing);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the header stays in place when the display changes', (
    tester,
  ) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.grid,
      reducedMotion: true,
    );
    await showFeatured(tester);
    final controller = controllerOf(tester);
    final title = find.text('Featured Projects');

    for (final from in ProjectView.values) {
      for (final to in ProjectView.values) {
        if (from == to) continue;
        controller.select(from);
        await helpers.frames(tester, 4);
        await showFeatured(tester);
        final before = tester.getTopLeft(title).dy;
        controller.select(to);
        await helpers.frames(tester, 4);
        final after = tester.getTopLeft(title).dy;
        expect(
          (after - before).abs(),
          lessThanOrEqualTo(1),
          reason: '$from to $to',
        );
      }
    }
    await helpers.unmount(tester);
  });

  testWidgets('leaving the grid while its video runs is safe', (tester) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.grid,
      reducedMotion: false,
    );
    await showFeatured(tester);
    expect(find.byType(ProjectVideoPlayer), findsWidgets);

    controllerOf(tester).select(ProjectView.stack);
    await helpers.frames(tester, 6);

    expect(find.byType(DepthStackView), findsOneWidget);
    expect(find.byType(ProjectVideoPlayer), findsNothing);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('the menu works from the keyboard', (tester) async {
    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.wall,
      reducedMotion: true,
    );
    await showFeatured(tester);
    final controller = controllerOf(tester);

    final button = find.byKey(const ValueKey('project-view-button'));
    tester.widget<OutlinedButton>(button).focusNode!.requestFocus();
    await helpers.frames(tester, 2);

    // Enter opens the menu, and the first item takes the focus.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await helpers.frames(tester, 4);
    expect(find.byKey(const ValueKey('project-view-grid')), findsOneWidget);

    // Arrow down moves to the next item, Enter picks it.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await helpers.frames(tester, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await helpers.frames(tester, 6);
    expect(controller.value, ProjectView.stack);
    expect(find.byType(DepthStackView), findsOneWidget);

    // Opening it again and pressing Escape leaves the view alone.
    tester.widget<OutlinedButton>(button).focusNode!.requestFocus();
    await helpers.frames(tester, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await helpers.frames(tester, 4);
    expect(find.byKey(const ValueKey('project-view-grid')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await helpers.frames(tester, 4);
    expect(find.byKey(const ValueKey('project-view-grid')), findsNothing);
    expect(controller.value, ProjectView.stack);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  for (final width in [375.0, 800.0, 1440.0]) {
    for (final language in ['en', 'ar']) {
      testWidgets('the header and menu fit $width px in $language', (
        tester,
      ) async {
        await helpers.pumpPage(
          tester,
          location: '/',
          width: width,
          language: language,
          view: ProjectView.grid,
          reducedMotion: true,
        );
        await showFeatured(tester);

        final button = find.byKey(const ValueKey('project-view-button'));
        expect(tester.getRect(button).right, lessThanOrEqualTo(width));

        await tester.tap(button);
        await helpers.frames(tester, 4);
        expect(tester.takeException(), isNull);

        for (final view in ProjectView.values) {
          final item = find.byKey(ValueKey('project-view-${view.name}'));
          expect(item, findsOneWidget);
          final rect = tester.getRect(item);
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(width));
        }
        await helpers.unmount(tester);
      });
    }
  }
}
