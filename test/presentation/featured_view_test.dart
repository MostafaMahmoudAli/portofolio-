import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/project_view/project_view_controller.dart';
import 'package:portfolio/presentation/pages/home_page.dart';
import 'package:portfolio/presentation/sections/featured/depth_stack.dart';
import 'package:portfolio/presentation/sections/featured/gallery_wall.dart';
import 'package:portfolio/presentation/sections/featured/project_grid.dart';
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
  final title = find.text('Featured Projects', skipOffstage: false);
  for (var i = 0; i < 30 && title.evaluate().isEmpty; i++) {
    scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
    await tester.pump();
  }
  expect(title, findsOneWidget);
  await Scrollable.ensureVisible(tester.element(title), alignment: 0);
  await helpers.frames(tester, 4);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    helpers.content = await const ContentRepository().load();
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });
  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  for (final view in ProjectView.values) {
    testWidgets('the ${view.name} view shows its own display', (tester) async {
      await helpers.pumpPage(
        tester,
        location: '/',
        view: view,
        reducedMotion: true,
      );
      await showFeatured(tester);

      expect(
        find.byType(ProjectGridView, skipOffstage: false),
        view == ProjectView.grid ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(DepthStackView, skipOffstage: false),
        view == ProjectView.stack ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(GalleryWallView, skipOffstage: false),
        view == ProjectView.wall ? findsOneWidget : findsNothing,
      );
      expect(find.text('Featured Projects'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }
}
