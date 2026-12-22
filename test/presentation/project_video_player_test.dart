import 'dart:async';

import 'package:flutter/material.dart';
import 'package:portfolio/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/models/project_video.dart';
import 'package:portfolio/core/theme/app_colors.dart';
import 'package:portfolio/presentation/widgets/project_video_player.dart';
import 'package:video_player/video_player.dart' show VideoPlayer;
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Records what the player asks the platform to do; never touches a real video.
class FakeVideoPlatform extends VideoPlayerPlatform {
  bool failCreate = false;
  int created = 0;
  final live = <int>{};
  final calls = <String>[];
  final volumes = <double>[];
  Duration duration = const Duration(seconds: 10);
  final positions = <int, Duration>{};
  final seeks = <(int, Duration)>[];
  final _events = <int, StreamController<VideoEvent>>{};

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    if (failCreate) throw PlatformException(code: 'load_failed');
    final id = created++;
    live.add(id);
    _events[id] = StreamController<VideoEvent>()
      ..add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: duration,
          size: const Size(9, 16),
        ),
      );
    return id;
  }

  @override
  Future<int?> create(DataSource dataSource) => createWithOptions(
    VideoCreationOptions(
      dataSource: dataSource,
      viewType: VideoViewType.textureView,
    ),
  );

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events[playerId]!.stream;

  @override
  Future<void> dispose(int playerId) async => live.remove(playerId);

  @override
  Future<void> play(int playerId) async => calls.add('play');

  @override
  Future<void> pause(int playerId) async => calls.add('pause');

  @override
  Future<void> setVolume(int playerId, double volume) async =>
      volumes.add(volume);

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    seeks.add((playerId, position));
    positions[playerId] = position;
  }

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async =>
      positions[playerId] ?? Duration.zero;

  void reportPosition(Duration position, {int? playerId}) {
    positions[playerId ?? live.first] = position;
  }

  void reportBuffering({int? playerId, bool end = false}) =>
      _events[playerId ?? live.first]!.add(
        VideoEvent(
          eventType: end
              ? VideoEventType.bufferingEnd
              : VideoEventType.bufferingStart,
        ),
      );

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();

  @override
  Widget buildView(int playerId) => const SizedBox.expand();
}

late FakeVideoPlatform platform;

/// The URL an [Image] points at, whether it is a plain network image or one
/// wrapped in a resize for the size it is drawn at.
String? imageUrl(Widget widget) {
  final provider = (widget as Image).image;
  if (provider is NetworkImage) return provider.url;
  if (provider is ResizeImage) {
    final child = provider.imageProvider;
    if (child is NetworkImage) return child.url;
  }
  return null;
}

/// Players stacked below a 1000 px spacer, in an 800 px tall viewport.
Future<ScrollController> pumpPlayers(
  WidgetTester tester, {
  int count = 1,
  bool reduceMotion = false,
  bool lazy = true,
}) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: reduceMotion);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  final scroll = ScrollController();
  addTearDown(scroll.dispose);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(extensions: const [AppPalette.light]),
      home: (lazy ? ListView.new : _eagerList)(
        controller: scroll,
        children: [
          const SizedBox(height: 1000),
          for (var i = 0; i < count; i++)
            SizedBox(
              height: 600,
              child: ProjectVideoPlayer(
                video: ProjectVideo(
                  src: 'media/v$i/demo.mp4',
                  poster: 'media/v$i/poster.jpg',
                  caption: null,
                ),
                title: 'Video $i',
              ),
            ),
          const SizedBox(height: 1000),
        ],
      ),
    ),
  );
  await settle(tester);
  return scroll;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> scrollTo(
  WidgetTester tester,
  ScrollController scroll,
  double y,
) async {
  scroll.jumpTo(y);
  await settle(tester);
}

/// A non-lazy list: every child stays mounted, however far off screen.
Widget _eagerList({
  ScrollController? controller,
  required List<Widget> children,
}) => SingleChildScrollView(
  controller: controller,
  child: Column(children: children),
);

/// Unmount so every controller (and its position timer) is disposed in-test.
Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await settle(tester);
  VideoControllerManager.instance.disposeAll();
}

void main() {
  setUpAll(() {
    VisibilityDetectorController.instance.updateInterval = Duration.zero;
  });

  setUp(() {
    platform = FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
  });

  testWidgets('no controller until visible, then autoplays muted', (
    tester,
  ) async {
    final scroll = await pumpPlayers(tester);
    expect(platform.created, 0);

    await scrollTo(tester, scroll, 800);
    expect(platform.created, 1);
    expect(platform.volumes, contains(0.0));
    expect(platform.calls, contains('play'));
    await unmount(tester);
  });

  testWidgets('pauses when scrolled away', (tester) async {
    final scroll = await pumpPlayers(tester);
    await scrollTo(tester, scroll, 800);
    await scrollTo(tester, scroll, 0);
    expect(platform.calls.last, 'pause');
    await unmount(tester);
  });

  testWidgets('same URL transfers ownership without sharing or leaking', (
    tester,
  ) async {
    Widget player(String owner) => SizedBox(
      key: ValueKey(owner),
      height: 200,
      child: const ProjectVideoPlayer(
        video: ProjectVideo(
          src: 'media/shared/web.mp4',
          poster: 'media/shared/web.jpg',
          caption: null,
        ),
        title: 'Shared demo',
      ),
    );
    Widget app({required bool first, required bool second}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(extensions: const [AppPalette.light]),
      home: Column(
        children: [if (first) player('home'), if (second) player('details')],
      ),
    );
    await tester.pumpWidget(app(first: true, second: false));
    await settle(tester);
    final original = VideoControllerManager.instance.controllerFor(
      'media/shared/web.mp4',
    );
    expect(original, isNotNull);
    await tester.pumpWidget(app(first: true, second: true));
    await settle(tester);
    final current = VideoControllerManager.instance.controllerFor(
      'media/shared/web.mp4',
    );
    expect(current, isNot(same(original)));
    expect(find.byType(VideoPlayer), findsOneWidget);
    await tester.pumpWidget(app(first: false, second: true));
    await settle(tester);
    expect(
      VideoControllerManager.instance.controllerFor('media/shared/web.mp4'),
      same(current),
    );
    expect(current!.value.isPlaying, isTrue);
    await unmount(tester);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    expect(platform.live, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'never more than four controllers; an evicted player drops back to its poster',
    (tester) async {
      // Not lazy, so player 0 stays mounted and must be evicted, not unmounted.
      final scroll = await pumpPlayers(tester, count: 5, lazy: false);
      for (final y in [800.0, 1400.0, 2000.0, 2600.0, 3200.0]) {
        await scrollTo(tester, scroll, y);
        // The controller's dispose finishes on a real-time tick, not fake time.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        expect(platform.live.length, lessThanOrEqualTo(4));
      }
      expect(platform.created, 5);
      expect(VideoControllerManager.instance.controllerCount, 4);
      // Player 0 was evicted: it falls back to its poster, so only the four
      // newer players keep a live VideoPlayer.
      final showing = <String>{};
      for (final player in tester.widgetList<ProjectVideoPlayer>(
        find.byType(ProjectVideoPlayer),
      )) {
        if (find
            .descendant(
              of: find.byWidget(player),
              matching: find.byType(VideoPlayer),
            )
            .evaluate()
            .isNotEmpty) {
          showing.add(player.video.src);
        }
      }
      expect(showing, hasLength(4));
      expect(showing, isNot(contains('media/v0/demo.mp4')));
      // The evicted player keeps its poster on screen.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Image &&
              (imageUrl(w) ?? '').endsWith('/media/v0/poster.jpg'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await unmount(tester);
    },
  );

  testWidgets('a tap unmutes', (tester) async {
    final scroll = await pumpPlayers(tester);
    await scrollTo(tester, scroll, 800);
    await tester.tap(find.byType(ProjectVideoPlayer));
    await settle(tester);
    expect(platform.volumes.last, 1.0);
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('a failed video shows a designed error card, not a player', (
    tester,
  ) async {
    platform.failCreate = true;
    final scroll = await pumpPlayers(tester);
    await scrollTo(tester, scroll, 800);
    expect(find.byType(VideoPlayer), findsNothing);
    // The failure reads as a designed panel, not as a broken image.
    expect(find.byIcon(Icons.videocam_off_outlined), findsOneWidget);
    expect(find.text('Video unavailable'), findsOneWidget);
    expect(find.text('Video 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('the poster decodes at the size it is drawn at', (tester) async {
    final scroll = await pumpPlayers(tester);
    await scrollTo(tester, scroll, 800);
    final poster = tester.widget<Image>(
      find.byWidgetPredicate(
        (w) =>
            w is Image && (imageUrl(w) ?? '').endsWith('/media/v0/poster.jpg'),
      ),
    );
    expect(poster.image, isA<ResizeImage>());
    expect((poster.image as ResizeImage).width, greaterThan(0));
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });

  testWidgets('reduced motion does not autoplay and offers a play button', (
    tester,
  ) async {
    final scroll = await pumpPlayers(tester, reduceMotion: true);
    await scrollTo(tester, scroll, 800);
    expect(platform.created, 1);
    expect(platform.calls, isNot(contains('play')));
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    await unmount(tester);
  });
}
