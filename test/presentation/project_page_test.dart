import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:portfolio/core/app_scope.dart';
import 'package:portfolio/core/data/content.dart';
import 'package:portfolio/core/data/content_repository.dart';
import 'package:portfolio/core/localization/locale_controller.dart';
import 'package:portfolio/core/models/localized_text.dart';
import 'package:portfolio/core/models/project.dart';
import 'package:portfolio/core/models/project_video.dart';
import 'package:portfolio/core/models/project_videos.dart';
import 'package:portfolio/core/models/project_screen.dart';
import 'package:portfolio/core/project_view/project_view_controller.dart';
import 'package:portfolio/core/router/app_router.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/core/theme/theme_controller.dart';
import 'package:portfolio/core/theme/app_colors.dart';
import 'package:portfolio/l10n/app_localizations.dart';
import 'package:portfolio/presentation/pages/home_page.dart';
import 'package:portfolio/presentation/pages/home_section.dart';
import 'package:portfolio/presentation/pages/not_found_page.dart';
import 'package:portfolio/presentation/pages/project_page.dart';
import 'package:portfolio/presentation/widgets/nav_bar.dart';
import 'package:portfolio/presentation/widgets/nav_menu_sheet.dart';
import 'package:portfolio/presentation/widgets/page_title.dart';
import 'package:portfolio/presentation/widgets/phone_frame.dart';
import 'package:portfolio/presentation/widgets/device_capture.dart';
import 'package:portfolio/presentation/widgets/project_placeholder.dart';
import 'package:portfolio/presentation/widgets/project_poster.dart';
import 'package:portfolio/presentation/widgets/project_facts_strip.dart';
import 'package:portfolio/presentation/widgets/project_notes_accordion.dart';
import 'package:portfolio/presentation/widgets/project_stat_row.dart';
import 'package:portfolio/presentation/widgets/project_walkthrough.dart';
import 'package:portfolio/presentation/widgets/video_platform_picker.dart';
import 'package:portfolio/presentation/widgets/project_video_player.dart';
import 'package:portfolio/presentation/sections/experience_section.dart';
import 'package:portfolio/presentation/sections/skills_section.dart';
import 'package:portfolio/presentation/sections/contact_section.dart';
import 'package:portfolio/presentation/sections/about_section.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

import 'project_video_player_test.dart' show FakeVideoPlatform;

late Content content;
late FakeVideoPlatform platform;

Future<void> frames(WidgetTester tester, [int count = 8]) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<GoRouter> pumpPage(
  WidgetTester tester, {
  String location = '/projects/remix',
  double width = 1440,
  String language = 'en',
  bool reducedMotion = false,
  Brightness brightness = Brightness.light,
  Content? data,
  GoRouter? routing,
  ProjectView view = ProjectView.wall,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: reducedMotion);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  SharedPreferences.setMockInitialValues({'projectView': view.name});
  final prefs = await SharedPreferences.getInstance();
  final theme = ThemeController(prefs);
  final locale = LocaleController(prefs, platformLocale: Locale(language));
  final projectView = ProjectViewController(prefs);
  final router = routing ?? createRouter(initialLocation: location);
  addTearDown(() {
    router.dispose();
    theme.dispose();
    locale.dispose();
    projectView.dispose();
  });
  await tester.pumpWidget(
    AppScope(
      content: data ?? content,
      theme: theme,
      locale: locale,
      projectView: projectView,
      child: MaterialApp.router(
        routerConfig: router,
        locale: Locale(language),
        theme: AppTheme.build(brightness, Locale(language)),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await frames(tester);
  return router;
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await frames(tester, 2);
  VideoControllerManager.instance.disposeAll();
}

/// The page's own vertical scroll.
///
/// The detail page also holds the stage's horizontal rail, so the first
/// scrollable in the tree is not always the page's.
ScrollPosition scrollOf(WidgetTester tester, Type page) {
  final scrollables = find.descendant(
    of: find.byType(page),
    matching: find.byType(Scrollable),
  );
  for (final element in scrollables.evaluate()) {
    final state = (element as StatefulElement).state as ScrollableState;
    if (state.position.axis == Axis.vertical) return state.position;
  }
  return tester
      .state<ScrollableState>(
        find
            .descendant(of: find.byType(page), matching: find.byType(Scrollable))
            .first,
      )
      .position;
}

Finder heroFor(String slug) => find.byWidgetPredicate(
  (widget) => widget is Hero && widget.tag == 'project-$slug',
);

/// The URL an [Image] points at, whether it is a plain network image or one
/// wrapped in a resize for the size it is drawn at.
String? imageUrlOf(Image image) {
  final provider = image.image;
  if (provider is NetworkImage) return provider.url;
  if (provider is ResizeImage) {
    final child = provider.imageProvider;
    if (child is NetworkImage) return child.url;
  }
  return null;
}

Future<void> bottom(WidgetTester tester, {Type page = ProjectPage}) async {
  final scroll = scrollOf(tester, page);
  for (var i = 0; i < 8; i++) {
    scroll.jumpTo(scroll.maxScrollExtent);
    await frames(tester, 2);
  }
}

Project testProject(
  int videos, {
  String? cover,
  List<ProjectScreen> screens = const [],
  bool featured = true,
}) => Project(
  slug: 'gallery-test',
  title: const LocalizedText(en: 'Gallery test', ar: 'اختبار المعرض'),
  subtitle: const LocalizedText(en: 'Subtitle', ar: 'عنوان فرعي'),
  featured: featured,
  order: 0,
  accent: '#7C5CFF',
  summary: const LocalizedText(en: 'Summary', ar: 'ملخص'),
  bullets: const [],
  tech: const [],
  status: null,
  cover: cover,
  screens: screens,
  videos: ProjectVideos(
    ios: videos > 1
        ? const ProjectVideo(
            src: 'media/test/ios.mp4',
            poster: 'media/test/ios.jpg',
            caption: LocalizedText(en: 'Caption 0', ar: 'شرح 0'),
          )
        : null,
    android: videos > 0
        ? ProjectVideo(
            src: 'media/test/android.mp4',
            poster: 'media/test/android.jpg',
            caption: LocalizedText(
              en: 'Caption ${videos > 1 ? 1 : 0}',
              ar: 'شرح ${videos > 1 ? 1 : 0}',
            ),
          )
        : null,
  ),
  links: const [],
);

Future<void> main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  content = await const ContentRepository().load();
  setUpAll(
    () => VisibilityDetectorController.instance.updateInterval = Duration.zero,
  );
  setUp(() {
    platform = FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
  });

  for (final language in ['en', 'ar']) {
    testWidgets('Milan demo stays Android with no duplicate Hero ($language)', (
      tester,
    ) async {
      await pumpPage(
        tester,
        location: '/projects/egypt-consulate-apps',
        language: language,
        width: 390,
      );
      final milan = find.byKey(
        const ValueKey('walkthrough-media/egypt-consulate-apps/milan-android.mp4'),
      );
      // Only the device stage carries the project's Hero. The stage is at the
      // top of the page, so this is checked before the walkthrough is scrolled
      // into view.
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Hero &&
              widget.tag == 'project-egypt-consulate-apps',
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      final scroll = scrollOf(tester, ProjectPage);
      for (var i = 0; i < 20 && milan.evaluate().isEmpty; i++) {
        scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
        await frames(tester, 2);
      }
      await Scrollable.ensureVisible(tester.element(milan), alignment: 0.5);
      await frames(tester);
      // The Milan recording is still the Android one, and it is a second
      // walkthrough panel rather than a second framed capture.
      expect(milan, findsOneWidget);
      expect(
        find.descendant(of: milan, matching: find.byType(ProjectVideoPlayer)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: milan, matching: find.byType(Hero)),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  testWidgets('pasted project link has Home underneath; Back returns home', (
    tester,
  ) async {
    final router = await pumpPage(tester);
    expect(find.byType(ProjectPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
    expect(find.byType(HomePage, skipOffstage: false), findsOneWidget);
    expect(router.canPop(), isTrue);
    final title = tester.widget<PageTitle>(
      find
          .descendant(
            of: find.byType(ProjectPage),
            matching: find.byType(PageTitle),
          )
          .first,
    );
    expect(
      title.title,
      'Remix — ${content.profile.pageTitleOf(const Locale('en'))}',
    );
    await tester.tap(find.byType(BackButton));
    await frames(tester);
    expect(find.byType(HomePage), findsOneWidget);
    await unmount(tester);
  });

  testWidgets(
    'go keeps home state and scroll; opaque page hides Home after fade',
    (tester) async {
      final router = await pumpPage(tester, location: '/');
      final home = tester.state(find.byType(HomePage));
      final scroll = scrollOf(tester, HomePage);
      scroll.jumpTo(600);
      await frames(tester);
      router.go('/projects/remix');
      await frames(tester);
      expect(find.byType(HomePage), findsNothing);
      expect(find.byType(HomePage, skipOffstage: false), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await frames(tester);
      expect(tester.state(find.byType(HomePage)), same(home));
      expect(scrollOf(tester, HomePage).pixels, 600);
      await unmount(tester);
    },
  );

  for (final language in ['en', 'ar']) {
    testWidgets('featured counter keeps "one of six" in $language', (tester) async {
      await pumpPage(
        tester,
        location: '/projects/egypt-abroad',
        language: language,
      );
      final counter = find.byKey(const ValueKey('featured-counter'));
      expect(counter, findsOneWidget);
      // The pair keeps its own direction, so Arabic does not read it backwards.
      expect(
        tester.widget<Directionality>(counter).textDirection,
        TextDirection.ltr,
      );
      expect(
        find.descendant(of: counter, matching: find.text('01 / 06')),
        findsOneWidget,
      );
      await unmount(tester);
    });
  }

  testWidgets('unknown slug and unknown path show NotFoundPage', (
    tester,
  ) async {
    final router = await pumpPage(tester, location: '/projects/not-a-project');
    expect(find.byType(NotFoundPage), findsOneWidget);
    expect(router.canPop(), isTrue);
    router.go('/missing/path');
    await frames(tester, 16);
    expect(find.byType(NotFoundPage), findsOneWidget);
    await unmount(tester);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('browser title restored after Back, nav and 404 in $language', (
      tester,
    ) async {
      final labels = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemChrome.setApplicationSwitcherDescription') {
            labels.add((call.arguments as Map)['label'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final router = await pumpPage(tester, location: '/', language: language);
      final l10n = AppLocalizations.of(tester.element(find.byType(HomePage)));
      final pageTitle = content.profile.pageTitleOf(Locale(language));
      expect(labels.last, pageTitle);
      router.go('/projects/remix');
      await frames(tester);
      expect(
        labels.last,
        '${content.projects.firstWhere((p) => p.slug == 'remix').title.of(Locale(language))} — $pageTitle',
      );
      await tester.tap(find.byType(BackButton));
      await frames(tester);
      expect(labels.last, pageTitle);
      router.go('/projects/remix');
      await frames(tester);
      await tester.tap(
        find.descendant(of: find.byType(NavBar), matching: find.text('MM')),
      );
      await frames(tester);
      expect(labels.last, pageTitle);
      for (final path in ['/projects/unknown', '/unknown']) {
        router.go('/projects/remix');
        await frames(tester);
        router.go(path);
        await frames(tester, 16);
        expect(labels.last, '${l10n.notFoundTitle} — $pageTitle');
      }
      await tester.tap(find.text(l10n.backHome));
      await frames(tester, 16);
      expect(labels.last, pageTitle);
      await unmount(tester);
    });

    for (final width in [375.0, 1440.0]) {
      testWidgets(
        'project nav reaches each home section at $width in $language',
        (tester) async {
          final router = await pumpPage(
            tester,
            language: language,
            width: width,
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(ProjectPage)),
          );
          for (final section in HomeSection.values) {
            router.go('/projects/remix');
            await frames(tester);
            if (width < 600) {
              await tester.tap(find.byIcon(Icons.menu_rounded));
              await frames(tester);
            }
            await tester.tap(
              find.descendant(
                of: find.byType(width < 600 ? NavMenuSheet : NavBar),
                matching: find.text(section.label(l10n)),
              ),
            );
            await frames(tester, 24);
            expect(find.byType(HomePage), findsOneWidget);
            expect(router.routeInformationProvider.value.uri.toString(), '/');
            expect(scrollOf(tester, HomePage).pixels, greaterThan(0));
            final target = switch (section) {
              HomeSection.about => find.byType(AboutSection),
              HomeSection.projects => find.text(l10n.featuredProjects),
              HomeSection.experience => find.byType(ExperienceSection),
              HomeSection.skills => find.byType(SkillsSection),
              HomeSection.contact => find.byType(ContactSection),
            };
            final rect = tester.getRect(target);
            expect(rect.bottom, greaterThan(72));
            expect(rect.top, lessThan(900));
            expect(tester.takeException(), isNull);
          }
          await unmount(tester);
        },
      );
    }
  }

  testWidgets('pasted section link scrolls after first layout', (tester) async {
    await pumpPage(tester, location: '/?section=skills', reducedMotion: true);
    final target = find.byType(SkillsSection);
    expect(tester.getRect(target).top, inInclusiveRange(-0.001, 900));
    expect(scrollOf(tester, HomePage).pixels, greaterThan(0));
    await unmount(tester);
  });

  testWidgets(
    'project logo consumes top request without replaying old scroll',
    (tester) async {
      final router = await pumpPage(
        tester,
        location: '/?section=experience',
        reducedMotion: true,
      );
      expect(scrollOf(tester, HomePage).pixels, greaterThan(0));
      router.go('/projects/remix');
      await frames(tester, 16);
      tester.widget<NavBar>(find.byType(NavBar)).onLogoTap();
      await frames(tester, 16);
      expect(scrollOf(tester, HomePage).pixels, 0);
      expect(router.routeInformationProvider.value.uri.toString(), '/');
      await frames(tester, 4);
      expect(scrollOf(tester, HomePage).pixels, 0);
      await unmount(tester);
    },
  );

  for (final cover in [null, 'media/custom/alternate.jpg']) {
    testWidgets(
      'videoless featured project shows the cover on the device stage for $cover',
      (tester) async {
        final project = testProject(0, cover: cover);
        await pumpPage(
          tester,
          location: '/projects/${project.slug}',
          data: Content(profile: content.profile, projects: [project]),
        );
        // The stage shows the capture; there is no wide landscape frame and no
        // walkthrough block for a project without a recording.
        expect(find.byType(DeviceCapture), findsOneWidget);
        expect(find.byType(ProjectWalkthrough), findsNothing);
        final capture = tester.widget<DeviceCapture>(find.byType(DeviceCapture));
        expect(capture.src, cover);
        expect(tester.takeException(), isNull);
        await unmount(tester);
      },
    );
  }

  testWidgets('the walkthrough letterboxes the capture and stays neutral', (
    tester,
  ) async {
    final project = testProject(1);
    await pumpPage(
      tester,
      location: '/projects/${project.slug}',
      data: Content(profile: content.profile, projects: [project]),
    );
    await tester.ensureVisible(find.byType(ProjectVideoPlayer));
    await frames(tester);
    final player = find.byType(ProjectVideoPlayer);
    // The portrait capture is letterboxed on a dark field, never cropped to
    // fill the 16:10 panel.
    final poster = tester.widget<Image>(
      find.descendant(of: player, matching: find.byType(Image)).first,
    );
    expect(poster.fit, BoxFit.contain);
    // The neutral placeholder keeps its treatment: an accentInk wash at 8%
    // with a 30% border, never a project accent.
    final placeholders = tester.widgetList<ProjectPlaceholder>(
      find.descendant(of: player, matching: find.byType(ProjectPlaceholder)),
    );
    expect(placeholders, isNotEmpty);
    for (final element
        in find
            .descendant(of: player, matching: find.byType(ProjectPlaceholder))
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
    await unmount(tester);
  });

  testWidgets('a failed video shows the designed error card', (tester) async {
    platform.failCreate = true;
    final project = testProject(1);
    await pumpPage(
      tester,
      location: '/projects/${project.slug}',
      data: Content(profile: content.profile, projects: [project]),
    );
    await tester.ensureVisible(find.byType(ProjectVideoPlayer));
    await frames(tester, 16);
    expect(find.byIcon(Icons.videocam_off_outlined), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ProjectVideoPlayer),
        matching: find.byType(ProjectPlaceholder),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('Back falls back to home when no page is underneath', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/standalone',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomePage()),
        GoRoute(
          path: '/standalone',
          builder: (context, state) => const ProjectPage(slug: 'remix'),
        ),
      ],
    );
    await pumpPage(tester, routing: router);
    expect(router.canPop(), isFalse);
    await tester.tap(find.byType(BackButton));
    await frames(tester, 16);
    expect(find.byType(HomePage), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('gallery keeps selection when crossing the phone breakpoint', (
    tester,
  ) async {
    final project = testProject(2);
    await pumpPage(
      tester,
      location: '/projects/${project.slug}',
      width: 375,
      data: Content(profile: content.profile, projects: [project]),
    );
    final picker = find.byType(VideoPlatformPicker);
    await tester.ensureVisible(picker);
    await frames(tester);
    tester.widget<VideoPlatformPicker>(picker).onChanged(VideoPlatform.android);
    await frames(tester);
    tester.view.physicalSize = const Size(1440, 900);
    await frames(tester);
    expect(find.text('Caption 0'), findsNothing);
    expect(find.text('Caption 1'), findsOneWidget);
    tester.view.physicalSize = const Size(375, 900);
    await frames(tester);
    expect(find.text('Caption 1'), findsOneWidget);
    expect(
      tester.widget<VideoPlatformPicker>(picker).selected,
      VideoPlatform.android,
    );
    await unmount(tester);
  });

  testWidgets('previous and next follow order and wrap at both ends', (
    tester,
  ) async {
    final sorted = [...content.projects]
      ..sort((a, b) => a.order.compareTo(b.order));
    await pumpPage(tester, location: '/projects/${sorted.first.slug}');
    await bottom(tester);
    await tester.tap(find.byKey(const ValueKey('previous-project')));
    await frames(tester);
    expect(
      tester.widget<ProjectPage>(find.byType(ProjectPage)).slug,
      sorted.last.slug,
    );
    await bottom(tester);
    await tester.tap(find.byKey(const ValueKey('next-project')));
    await frames(tester);
    expect(
      tester.widget<ProjectPage>(find.byType(ProjectPage)).slug,
      sorted.first.slug,
    );
    for (final project in sorted.skip(1)) {
      await bottom(tester);
      await tester.tap(find.byKey(const ValueKey('next-project')));
      await frames(tester);
      expect(
        tester.widget<ProjectPage>(find.byType(ProjectPage)).slug,
        project.slug,
      );
    }
    await bottom(tester);
    await tester.tap(find.byKey(const ValueKey('previous-project')));
    await frames(tester);
    expect(
      tester.widget<ProjectPage>(find.byType(ProjectPage)).slug,
      sorted[sorted.length - 2].slug,
    );
    await unmount(tester);
  });

  testWidgets(
    'the landing plate and the device stage share a static Hero; flight creates no controller',
    (tester) async {
      final router = await pumpPage(tester, location: '/');
      final scroll = scrollOf(tester, HomePage);
      for (var i = 0; i < 25 && heroFor('remix').evaluate().isEmpty; i++) {
        scroll.jumpTo((scroll.pixels + 400).clamp(0, scroll.maxScrollExtent));
        await frames(tester, 2);
      }
      expect(heroFor('remix'), findsOneWidget);
      await tester.ensureVisible(heroFor('remix'));
      await frames(tester, 14);
      // video_player completes disposal on a real-time tick.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      // The plate belongs to the gallery band, not to a card.
      expect(
        find.ancestor(
          of: heroFor('remix'),
          matching: find.byKey(const ValueKey('gallery-band-remix')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: heroFor('remix'),
          matching: find.byType(ProjectVideoPlayer),
        ),
        findsNothing,
      );
      final created = platform.created;
      router.go('/projects/remix');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(platform.created, created);
      // A static poster is in the overlay while both routes are transitioning.
      expect(
        find.byElementPredicate(
          (element) =>
              element.widget is ProjectPoster &&
              element.findAncestorWidgetOfExactType<HomePage>() == null &&
              element.findAncestorWidgetOfExactType<ProjectPage>() == null,
        ),
        findsOneWidget,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      expect(platform.live.length, lessThanOrEqualTo(4));
      await frames(tester);
      expect(heroFor('remix'), findsOneWidget);
      expect(
        find.descendant(
          of: heroFor('remix'),
          matching: find.byType(PhoneFrame),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: heroFor('remix'),
          matching: find.byType(ProjectVideoPlayer),
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    },
  );

  testWidgets('reduced motion has zero-duration routes and no Hero', (
    tester,
  ) async {
    final router = await pumpPage(tester, location: '/', reducedMotion: true);
    router.go('/projects/remix');
    await tester.pump();
    await tester.pump();
    final route = ModalRoute.of(tester.element(find.byType(ProjectPage)))!;
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
    expect(find.byType(HomePage), findsNothing);
    expect(heroFor('remix'), findsNothing);
    await unmount(tester);
  });

  for (final width in [375.0, 768.0, 1440.0]) {
    for (final count in [1, 2]) {
      testWidgets('walkthrough with $count videos at $width px', (tester) async {
        final project = testProject(count);
        await pumpPage(
          tester,
          location: '/projects/${project.slug}',
          width: width,
          data: Content(profile: content.profile, projects: [project]),
        );
        await tester.ensureVisible(find.byType(ProjectWalkthrough));
        await frames(tester);
        final picker = find.byType(VideoPlatformPicker);
        expect(picker, count == 2 ? findsOneWidget : findsNothing);
        expect(find.text('Caption 0'), findsOneWidget);
        if (count == 2) {
          await tester.ensureVisible(picker);
          await frames(tester);
          tester
              .widget<VideoPlatformPicker>(picker)
              .onChanged(VideoPlatform.android);
          await frames(tester);
          expect(find.text('Caption 1'), findsOneWidget);
          expect(find.text('Caption 0'), findsNothing);
        }
        expect(platform.live.length, lessThanOrEqualTo(4));
        expect(tester.takeException(), isNull);
        await unmount(tester);
      });
    }
    for (final language in ['en', 'ar']) {
      for (final slug in ['remix', 'egypt-consulate-apps', 'daily-tasks']) {
        testWidgets('$slug fits $width px in $language throughout scroll', (
          tester,
        ) async {
          await pumpPage(
            tester,
            location: '/projects/$slug',
            width: width,
            language: language,
          );
          expect(find.byType(ProjectPage), findsOneWidget);
          expect(
            Directionality.of(tester.element(find.byType(ProjectPage))),
            language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          final scroll = scrollOf(tester, ProjectPage);
          for (var y = 0.0; y < scroll.maxScrollExtent + 500; y += 400) {
            scroll.jumpTo(y.clamp(0, scroll.maxScrollExtent));
            await frames(tester, 3);
            expect(tester.takeException(), isNull, reason: 'offset $y');
          }
          await unmount(tester);
        });
      }
    }
  }

  for (final width in [375.0, 800.0, 1440.0]) {
    testWidgets('the rail swaps the frame and keeps one selected thumb at $width', (
      tester,
    ) async {
      await pumpPage(tester, location: '/projects/egypt-abroad', width: width);
      final rail = find.byKey(const ValueKey('device-rail'));
      expect(rail, findsOneWidget);
      final thumbs = find.descendant(
        of: rail,
        matching: find.byType(AnimatedContainer),
      );
      // The rail is lazy and scrolls: it holds eight frames, but only the
      // ones in view are built.
      expect(thumbs.evaluate().length, greaterThan(0));
      expect(thumbs.evaluate().length, lessThanOrEqualTo(8));
      // The device shows the first frame, and the frame list never repeats a
      // picture: the cover is byte-identical to the first screen.
      expect(
        tester.widget<DeviceCapture>(find.byType(DeviceCapture)).src,
        'media/egypt-abroad/screens/01.jpg',
      );
      final urls = tester
          .widgetList<Image>(
            find.descendant(of: rail, matching: find.byType(Image)),
          )
          .map(imageUrlOf)
          .whereType<String>()
          .toList();
      expect(urls.toSet().length, urls.length);
      expect(urls.any((url) => url.endsWith('/cover.jpg')), isFalse);

      await tester.tap(thumbs.at(2));
      await frames(tester);
      expect(
        tester.widget<DeviceCapture>(find.byType(DeviceCapture)).src,
        'media/egypt-abroad/screens/03.jpg',
      );
      // Only the selected thumb carries the accent border.
      final borders = tester.widgetList<AnimatedContainer>(thumbs).toList();
      for (var i = 0; i < borders.length; i++) {
        final border =
            (borders[i].decoration as BoxDecoration).border! as Border;
        expect(border.top.width, i == 2 ? 1.6 : 1, reason: 'thumb $i');
        expect(
          border.top.color,
          i == 2 ? AppPalette.light.accentInk : AppPalette.light.surfaceBorder,
          reason: 'thumb $i',
        );
      }
      // The rail scrolls inside the column: nothing overflows the page.
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  }

  testWidgets('the rail still swaps the frame after the page scrolls', (
    tester,
  ) async {
    await pumpPage(tester, location: '/projects/daily-tasks');
    scrollOf(tester, ProjectPage).jumpTo(300);
    await frames(tester, 2);
    await tester.tap(
      find
          .descendant(
            of: find.byKey(const ValueKey('device-rail')),
            matching: find.byType(InkWell),
          )
          .at(2),
      warnIfMissed: false,
    );
    await frames(tester);
    expect(
      tester.widget<DeviceCapture>(find.byType(DeviceCapture)).src,
      'media/daily-tasks/screens/android-import-03.jpg',
    );
    await unmount(tester);
  });

  testWidgets('the chosen frame survives a long scroll', (tester) async {
    await pumpPage(tester, location: '/projects/egypt-abroad', width: 600);
    final rail = find.byKey(const ValueKey('device-rail'));
    final thumbs = find.descendant(
      of: rail,
      matching: find.byType(AnimatedContainer),
    );
    await tester.tap(thumbs.at(2));
    await frames(tester);
    expect(
      tester.widget<DeviceCapture>(find.byType(DeviceCapture)).src,
      'media/egypt-abroad/screens/03.jpg',
    );

    // The stage sits in a lazy sliver: scrolling far away and back must not
    // throw the chosen frame away.
    final scroll = scrollOf(tester, ProjectPage);
    scroll.jumpTo(scroll.maxScrollExtent);
    await frames(tester, 4);
    // The stage is gone from the tree this far down: it was really rebuilt.
    expect(find.byType(DeviceCapture), findsNothing);
    scroll.jumpTo(0);
    await frames(tester, 4);
    expect(find.byType(DeviceCapture), findsOneWidget);

    expect(
      tester.widget<DeviceCapture>(find.byType(DeviceCapture)).src,
      'media/egypt-abroad/screens/03.jpg',
    );
    await unmount(tester);
  });

  testWidgets('the technical notes accordion opens and closes', (tester) async {
    await pumpPage(tester, location: '/projects/egypt-abroad');
    final accordion = find.byType(ProjectNotesAccordion);
    // The header must clear the nav bar, so the accordion is brought to the
    // middle of the viewport, not to its very top.
    await Scrollable.ensureVisible(
      tester.element(accordion),
      alignment: 0.5,
    );
    await frames(tester);
    // The notes start folded away.
    expect(find.text('Architecture'), findsNothing);
    await tester.tap(
      find.descendant(of: accordion, matching: find.byType(InkWell)).first,
    );
    await frames(tester, 12);
    expect(find.text('Architecture'), findsOneWidget);
    expect(find.text('Delivery'), findsOneWidget);
    await tester.tap(
      find.descendant(of: accordion, matching: find.byType(InkWell)).first,
    );
    await frames(tester, 12);
    expect(find.text('Architecture'), findsNothing);
    await unmount(tester);
  });

  testWidgets('reduced motion opens the notes instantly', (tester) async {
    await pumpPage(
      tester,
      location: '/projects/egypt-abroad',
      reducedMotion: true,
    );
    final accordion = find.byType(ProjectNotesAccordion);
    await Scrollable.ensureVisible(
      tester.element(accordion),
      alignment: 0.5,
    );
    await frames(tester);
    await tester.tap(
      find.descendant(of: accordion, matching: find.byType(InkWell)).first,
    );
    // One frame is enough: the body does not animate.
    await tester.pump();
    expect(find.text('Architecture'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('focus reaches the rail thumb and the accordion header', (
    tester,
  ) async {
    await pumpPage(tester, location: '/projects/egypt-abroad');
    final rail = find.byKey(const ValueKey('device-rail'));
    final thumbFocus = tester.widget<Focus>(
      find.descendant(of: rail, matching: find.byType(Focus)).first,
    );
    thumbFocus.focusNode!.requestFocus();
    await frames(tester, 12);
    final border =
        (tester
                .widget<AnimatedContainer>(
                  find
                      .descendant(
                        of: rail,
                        matching: find.byType(AnimatedContainer),
                      )
                      .first,
                )
                .decoration as BoxDecoration)
            .border! as Border;
    // The focused control shows the mint ring.
    expect(border.top.color, AppPalette.light.accentInk);

    final accordion = find.byType(ProjectNotesAccordion);
    await Scrollable.ensureVisible(
      tester.element(accordion),
      alignment: 0.5,
    );
    await frames(tester);
    final headerFocus = tester.widget<Focus>(
      find.descendant(of: accordion, matching: find.byType(Focus)).first,
    );
    headerFocus.focusNode!.requestFocus();
    await frames(tester, 12);
    final decoration = tester.widget<DecoratedBox>(
      find
          .descendant(of: accordion, matching: find.byType(DecoratedBox))
          .first,
    );
    expect(
      ((decoration.decoration as BoxDecoration).border! as Border).top.color,
      AppPalette.light.accentInk,
    );
    await unmount(tester);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('the facts strip and the stats row read the data in $language', (
      tester,
    ) async {
      await pumpPage(
        tester,
        location: '/projects/egypt-abroad',
        language: language,
      );
      final facts = find.byType(ProjectFactsStrip);
      await tester.ensureVisible(facts);
      await frames(tester);
      expect(find.text('23'), findsOneWidget);
      expect(find.text('57'), findsOneWidget);
      if (language == 'en') {
        expect(find.text('ROLE'), findsOneWidget);
        expect(find.text('Flutter Developer'), findsOneWidget);
        expect(find.text('MODULES'), findsOneWidget);
      } else {
        expect(find.text('الدور'), findsOneWidget);
        expect(find.text('مطوّر تطبيقات فلاتر'), findsOneWidget);
        expect(find.text('وحدة'), findsOneWidget);
      }
      await unmount(tester);
    });
  }

  testWidgets('a project without data renders no empty headings', (
    tester,
  ) async {
    await pumpPage(tester, location: '/projects/rehlati-uae');
    expect(find.byType(ProjectFactsStrip), findsNothing);
    expect(find.byType(ProjectStatRow), findsNothing);
    expect(find.byType(ProjectNotesAccordion), findsNothing);
    expect(find.byType(ProjectWalkthrough), findsNothing);
    expect(find.text('WALKTHROUGH'), findsNothing);
    expect(find.text('TECHNICAL NOTES'), findsNothing);
    expect(find.text('AT A GLANCE'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('store links, the platform picker and the Milan recording stay', (
    tester,
  ) async {
    await pumpPage(tester, location: '/projects/egypt-consulate-apps');
    // All eight store links are still on the page.
    expect(find.text('Google Play'), findsNWidgets(4));
    expect(find.text('App Store'), findsNWidgets(4));
    expect(find.text('Kuwait'), findsOneWidget);

    await pumpPage(tester, location: '/projects/alkharj-business-guide');
    final picker = find.byType(VideoPlatformPicker);
    await tester.ensureVisible(picker);
    await frames(tester);
    expect(picker, findsOneWidget);

    await pumpPage(tester, location: '/projects/egypt-consulate-apps');
    final milan = find.byKey(
      const ValueKey('walkthrough-media/egypt-consulate-apps/milan-android.mp4'),
    );
    expect(milan, findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
