// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get platformIos => 'iOS';

  @override
  String get platformAndroid => 'Android';

  @override
  String get seekBack5 => 'Back 5 seconds';

  @override
  String get seekForward5 => 'Forward 5 seconds';

  @override
  String get videoPosition => 'Video position';

  @override
  String get screens => 'Screens';

  @override
  String get closeScreens => 'Close screenshots';

  @override
  String get previousScreen => 'Previous screenshot';

  @override
  String get nextScreen => 'Next screenshot';

  @override
  String screenshotOf(int number, int total) {
    return 'Screenshot $number of $total';
  }

  @override
  String get navAbout => 'About';

  @override
  String get showAll => 'Show all';

  @override
  String get showLess => 'Show less';

  @override
  String get navProjects => 'Projects';

  @override
  String get navExperience => 'Experience';

  @override
  String get navSkills => 'Skills';

  @override
  String get navContact => 'Contact';

  @override
  String get availability => 'Open to Flutter roles · Alexandria, Remote';

  @override
  String get eyebrowAbout => 'The approach';

  @override
  String get eyebrowProjects => 'Selected work';

  @override
  String get eyebrowExperience => 'The journey';

  @override
  String get eyebrowSkills => 'The toolkit';

  @override
  String get eyebrowContact => 'Let\'s connect';

  @override
  String get resume => 'Resume';

  @override
  String get menu => 'Menu';

  @override
  String get playVideo => 'Play video';

  @override
  String get pauseVideo => 'Pause video';

  @override
  String get muteVideo => 'Mute video';

  @override
  String get unmuteVideo => 'Unmute video';

  @override
  String get closeMenu => 'Close menu';

  @override
  String get themeToDark => 'Switch to dark theme';

  @override
  String get themeToLight => 'Switch to light theme';

  @override
  String get languageToggleLabel => 'ع';

  @override
  String get languageToggleTooltip => 'التبديل إلى العربية';

  @override
  String get languages => 'Languages';

  @override
  String get contactCta => 'Let\'s build something great together.';

  @override
  String get copyEmail => 'Copy email';

  @override
  String get emailCopied => 'Email copied';

  @override
  String get sendEmail => 'Send email';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get backToTop => 'Back to top';

  @override
  String footerCredit(int year) {
    return 'Built with Flutter · © $year';
  }

  @override
  String projectComingSoon(String slug) {
    return 'The page for $slug is coming soon.';
  }

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundBody => 'This page doesn\'t exist.';

  @override
  String get backHome => 'Back to home';

  @override
  String get heroRoleMobile => 'Mobile App Developer';

  @override
  String get heroRoleCrossPlatform => 'Cross-platform Specialist';

  @override
  String get heroRoleCleanCode => 'Clean Code Advocate';

  @override
  String get viewProjects => 'View projects';

  @override
  String get downloadResume => 'Download resume';

  @override
  String get github => 'GitHub';

  @override
  String get linkedin => 'LinkedIn';

  @override
  String get email => 'Email';

  @override
  String get capabilityArchitectureTitle => 'Clean Architecture';

  @override
  String get capabilityArchitectureBody =>
      'Feature-first modules with clear layers, testable use cases and dependency injection.';

  @override
  String get capabilityReleasesTitle => 'Store releases';

  @override
  String get capabilityReleasesBody =>
      'Release updates to Play Console and App Store Connect, gated by CI.';

  @override
  String get capabilityMediaTitle => 'Media & FFmpeg';

  @override
  String get capabilityMediaBody =>
      'On-device video and audio editing with FFmpeg, CameraX and custom pipelines.';

  @override
  String get featuredProjects => 'Featured Projects';

  @override
  String get moreProjects => 'More Projects';

  @override
  String get details => 'Details';

  @override
  String get changeView => 'Change view';

  @override
  String get viewGrid => 'Grid';

  @override
  String get viewStack => 'Depth stack';

  @override
  String get viewWall => 'Gallery wall';

  @override
  String openProject(String title) {
    return 'View project: $title';
  }

  @override
  String get moreOnGithub => 'More on GitHub';

  @override
  String get viewOnGitHub => 'View on GitHub';

  @override
  String get viewLive => 'View live site';

  @override
  String get previousProject => 'Previous project';

  @override
  String get nextProject => 'Next project';

  @override
  String projectPosition(int current, int total) {
    return 'Project $current of $total';
  }

  @override
  String selectVideo(int number) {
    return 'Play video $number';
  }

  @override
  String get featuredProjectsIntro =>
      'Selected work, presented like plates in a gallery.';

  @override
  String get atAGlance => 'At a glance';

  @override
  String get whatIOwned => 'What I owned';

  @override
  String get technicalNotes => 'Technical notes';

  @override
  String get walkthrough => 'Walkthrough';

  @override
  String get relatedWork => 'Related work';

  @override
  String showScreen(int number) {
    return 'Show screen $number';
  }

  @override
  String get expandNotes => 'Expand technical notes';

  @override
  String get collapseNotes => 'Collapse technical notes';

  @override
  String get bufferingVideo => 'Buffering video';

  @override
  String get videoUnavailable => 'Video unavailable';
}
