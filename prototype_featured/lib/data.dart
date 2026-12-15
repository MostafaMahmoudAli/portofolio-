/// Featured project data mirrored from assets/data/projects.json, with the
/// accent stripped: the real presentation layer ignores project accents, so the
/// cinematic look has to come from graphite + mint alone.
class ProtoProject {
  const ProtoProject({
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.tech,
    required this.status,
    required this.cover,
    required this.hasMedia,
    this.screens = const [],
    this.bullets = const [],
    this.facts = const [],
    this.stats = const [],
    this.videoCaption = '',
  });

  final String slug;
  final String title;
  final String subtitle;
  final String summary;
  final List<String> tech;
  final String status;

  /// Path relative to the web root, or null when the project has no assets.
  final String? cover;

  /// False for the two projects whose media folder does not exist on disk.
  final bool hasMedia;

  /// Real in-app screenshots, relative to the web root.
  final List<String> screens;

  /// The achievement bullets, as they read on the detail page.
  final List<String> bullets;

  /// A facts row: (label, value) pairs. Rendered as a definition strip.
  final List<(String, String)> facts;

  /// A stats block: (value, label) pairs.
  final List<(String, String)> stats;

  /// The caption under the walkthrough video.
  final String videoCaption;
}

const featured = <ProtoProject>[
  ProtoProject(
    slug: 'egypt-abroad',
    title: 'Egypt Abroad',
    subtitle: 'Consular services super-app for Egyptians abroad',
    summary:
        'Consular services super-app for Egyptians abroad, built from scratch '
        'with the team at AppRock, in Arabic and English.',
    tech: ['Flutter', 'Clean Architecture', 'Cubit', 'Dio', 'Firebase'],
    status: 'Live on both stores',
    cover: 'media/egypt-abroad/cover.jpg',
    hasMedia: true,
    bullets: [
      'Citizens book, reschedule and cancel consulate appointments for themselves '
          'and family members, track fees and file complaints with ticket chat.',
      'Real-time AI assistant on a custom Server-Sent Events client over Dio, '
          'with stream cancellation, an idle watchdog and resumption after a '
          'dropped connection.',
      'OCR national-ID verification that checks both card sides against typed '
          'input, plus root/jailbreak gating, biometric sign-in, Firebase App '
          'Check and QR device linking.',
      'Feature modules owned end-to-end across a 23-module Clean Architecture '
          'codebase with 57 test suites, deep links and actionable push '
          'notifications.',
    ],
    facts: [
      ('Role', 'Flutter Developer'),
      ('Team', 'AppRock'),
      ('Platforms', 'Android · iOS'),
      ('Status', 'Live on both stores'),
      ('Period', '2024 — now'),
    ],
    stats: [
      ('23', 'modules'),
      ('57', 'test suites'),
      ('3', 'build flavors'),
      ('2', 'languages'),
    ],
    videoCaption: 'Consular services walkthrough',
    screens: [
      'media/egypt-abroad/screens/01.jpg',
      'media/egypt-abroad/screens/02.jpg',
      'media/egypt-abroad/screens/03.jpg',
      'media/egypt-abroad/screens/04.jpg',
    ],
  ),
  ProtoProject(
    slug: 'egypt-consulate-apps',
    title: 'Egypt Consulate Apps',
    subtitle: 'Kuwait, Riyadh, Jeddah & Milan — four missions, one codebase',
    summary:
        'Four consulate apps built at AppRock from a single Flutter codebase — '
        '310K+ Google Play downloads and 8 live store listings.',
    tech: ['Flutter', 'Flavors', 'Deep Links', 'Firebase'],
    status: 'Live on Google Play & App Store — 8 listings',
    cover: 'media/egypt-consulate-apps/cover.jpg',
    hasMedia: true,
    bullets: [
      'Develop four separate consulate apps at AppRock and ship release updates '
          'from one Flutter codebase using flavor-based builds — three Gulf '
          'missions and one in Europe.',
      'Each app ships region-specific feature sets, branding and store '
          'listings.',
      'Together they reach 310K+ Google Play downloads; Riyadh is rated 4.5 '
          'stars from 2.2K+ reviews.',
      'Releases go to Google Play Console and App Store Connect through signed '
          'builds, test tracks, TestFlight and staged rollouts, promoted via '
          'GitHub Actions release gates.',
    ],
    facts: [
      ('Role', 'Flutter Developer'),
      ('Team', 'AppRock'),
      ('Missions', 'Kuwait · Riyadh · Jeddah · Milan'),
      ('Listings', '8 live store listings'),
      ('Period', '2024 — now'),
    ],
    stats: [
      ('310K+', 'downloads'),
      ('8', 'store listings'),
      ('1', 'codebase'),
      ('4.5★', 'Riyadh rating'),
    ],
    videoCaption: 'Kuwait consulate walkthrough',
    screens: [
      'media/egypt-consulate-apps/screens/01.jpg',
      'media/egypt-consulate-apps/screens/02.jpg',
      'media/egypt-consulate-apps/screens/03.jpg',
    ],
  ),
  ProtoProject(
    slug: 'new-courier-app',
    title: 'New Courier App',
    subtitle: 'Delivery tracking with Google Maps — live location & sync',
    summary:
        'A delivery-tracking app with real-time location, offline SQLite '
        'support and deep-linked push notifications.',
    tech: ['Flutter', 'Google Maps', 'SQLite', 'FCM'],
    status: 'Private distribution (Android)',
    cover: null,
    hasMedia: false,
    bullets: [
      'Built delivery tracking with Google Maps, real-time location and '
          'offline support via SQLite, syncing against REST APIs when '
          'connectivity returns.',
      'Implemented FCM with deep-linked actionable notifications that route '
          'correctly even from a cold start, plus native location and camera '
          'modules over platform channels.',
    ],
    facts: [
      ('Role', 'Flutter Developer'),
      ('Platform', 'Android'),
      ('Offline', 'SQLite + REST sync'),
      ('Status', 'Private distribution'),
    ],
    stats: [('2', 'platform channels'), ('1', 'offline store')],
    videoCaption: 'Live tracking on the map',
  ),
  ProtoProject(
    slug: 'alkharj-business-guide',
    title: 'Alkharj Business Guide',
    subtitle: 'Mobile app & web admin panel — local businesses directory',
    summary:
        'A business directory for Alkharj city with category filters, '
        'proximity search and Firebase phone auth, plus a web admin panel.',
    tech: ['Flutter', 'BLoC', 'Freezed', 'MVVM', 'Firebase'],
    status: 'Live on both stores',
    cover: null,
    hasMedia: false,
    bullets: [
      'Local business and store directory for Alkharj city with category '
          'filters, proximity search, social links and Firebase phone-number '
          'authentication.',
      'Backed by a responsive web admin panel for listing management.',
    ],
    facts: [
      ('Role', 'Flutter Developer'),
      ('Platforms', 'Android · iOS · Web'),
      ('Auth', 'Firebase phone'),
      ('Extras', 'Admin panel'),
    ],
    stats: [('2', 'surfaces'), ('1', 'admin panel')],
    videoCaption: 'Browsing the directory',
  ),
  ProtoProject(
    slug: 'remix',
    title: 'Remix',
    subtitle: 'Short-form video editor — duet, trim, sound reuse & import',
    summary:
        'A TikTok-style remix toolkit built on FFmpeg compositing — lag-free '
        'scrubbing and 0.5x–3x speed baked into exports.',
    tech: ['Flutter', 'Cubit', 'FFmpegKit', 'CameraX'],
    status: 'Private repository — walkthrough on request',
    cover: 'media/remix/cover.jpg',
    hasMedia: true,
    bullets: [
      'Built video trimming, side-by-side duet recording and sound reuse using '
          'Cubit state machines and FFmpeg compositing.',
      'Added gallery imports, playback-speed export, thumbnail timelines and a '
          'filterable saved-video library with sharing and gallery export.',
      'Implemented cancellable FFmpeg processing, temporary-file cleanup and '
          'original-audio-only duet recording to prevent microphone echo.',
    ],
    facts: [
      ('Role', 'Flutter Developer'),
      ('Platform', 'Android'),
      ('Engine', 'FFmpegKit'),
      ('Status', 'Private repository'),
      ('Speed', '0.5× — 3× baked in'),
    ],
    stats: [
      ('0.5–3×', 'export speed'),
      ('3', 'core features'),
      ('2', 'platform APIs'),
    ],
    videoCaption: 'Duet + speed',
    screens: [
      'media/remix/screens/android-import-01.jpg',
      'media/remix/screens/android-import-02.jpg',
      'media/remix/screens/android-import-03.jpg',
    ],
  ),
  ProtoProject(
    slug: 'daily-tasks',
    title: 'Daily Tasks',
    subtitle: 'Offline task app with real ringing alarms — Android & iOS',
    summary:
        'An offline task app for Android and iOS whose reminders ring as real '
        'alarms. No account, no internet: everything stays on the device.',
    tech: ['Flutter', 'Riverpod', 'Hive', 'Clean Architecture'],
    status: 'Offline-first, alarms, no account',
    cover: 'media/daily-tasks/cover.jpg',
    hasMedia: true,
    bullets: [
      'Tasks with sub-tasks and repeat rules (once, daily, chosen weekdays or '
          'days of the month), each ringing a full-screen alarm with Stop and '
          'Mark done.',
      'Today view with a week strip and progress bar, a monthly commitment '
          'figure, Arabic (RTL), English and Spanish, and light and dark '
          'themes.',
      'Clean Architecture with Riverpod and Hive; a scheduler keeps a rolling '
          'window of upcoming alarms under the iOS limit, with recurrence and '
          'statistics unit-tested.',
    ],
    facts: [
      ('Role', 'Flutter Developer'),
      ('Platforms', 'Android · iOS'),
      ('State', 'Riverpod · Hive'),
      ('Network', 'Fully offline'),
      ('Languages', 'AR · EN · ES'),
    ],
    stats: [
      ('3', 'languages'),
      ('0', 'network calls'),
      ('2', 'themes'),
    ],
    videoCaption: 'Tasks and a ringing alarm',
    screens: [
      'media/daily-tasks/screens/android-import-01.jpg',
      'media/daily-tasks/screens/android-import-02.jpg',
      'media/daily-tasks/screens/android-import-03.jpg',
    ],
  ),
];
