import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/app_scope.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/project_view/project_view_controller.dart';
import 'package:portfolio/presentation/pages/classic_project_page.dart';
import 'package:portfolio/presentation/pages/home_page.dart';
import 'package:portfolio/presentation/pages/project_page.dart';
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
  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  for (final view in ProjectView.values) {
    testWidgets('${view.name} opens its own details page', (tester) async {
      await helpers.pumpPage(
        tester,
        location: '/projects/remix',
        view: view,
        reducedMotion: true,
      );

      if (view == ProjectView.wall) {
        expect(find.byType(ProjectPage), findsOneWidget);
        expect(find.byType(ClassicProjectPage), findsNothing);
      } else {
        expect(find.byType(ClassicProjectPage), findsOneWidget);
        expect(find.byType(ProjectPage), findsNothing);
      }
      expect(tester.takeException(), isNull);
      await helpers.unmount(tester);
    });
  }

  testWidgets('changing the view changes the page a project opens', (
    tester,
  ) async {
    final router = await helpers.pumpPage(
      tester,
      location: '/projects/remix',
      view: ProjectView.wall,
      reducedMotion: true,
    );
    expect(find.byType(ProjectPage), findsOneWidget);

    router.go('/');
    await helpers.frames(tester, 4);
    AppScope.of(
      tester.element(find.byType(HomePage)),
    ).projectView.select(ProjectView.grid);
    await helpers.frames(tester, 4);

    router.go('/projects/remix');
    await helpers.frames(tester, 8);

    expect(find.byType(ClassicProjectPage), findsOneWidget);
    expect(find.byType(ProjectPage), findsNothing);
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });

  testWidgets('opening a project from the wall updates the address', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );

    await helpers.pumpPage(
      tester,
      location: '/',
      view: ProjectView.wall,
      reducedMotion: true,
    );

    final band = find.byKey(const ValueKey('gallery-band-egypt-abroad'));
    for (var i = 0; i < 40 && band.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.pump();
    }
    await helpers.frames(tester, 4);
    expect(band, findsOneWidget);

    await tester.tap(band);
    await helpers.frames(tester, 8);

    final updates = calls
        .where((call) => call.method == 'routeInformationUpdated')
        .toList();
    expect(updates, isNotEmpty);
    final arguments = updates.last.arguments as Map<Object?, Object?>;
    expect(arguments['uri'], '/projects/egypt-abroad');
    expect(tester.takeException(), isNull);
    await helpers.unmount(tester);
  });
}
