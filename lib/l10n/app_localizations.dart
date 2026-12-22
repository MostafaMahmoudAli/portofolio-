import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @platformIos.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get platformIos;

  /// No description provided for @platformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get platformAndroid;

  /// No description provided for @seekBack5.
  ///
  /// In en, this message translates to:
  /// **'Back 5 seconds'**
  String get seekBack5;

  /// No description provided for @seekForward5.
  ///
  /// In en, this message translates to:
  /// **'Forward 5 seconds'**
  String get seekForward5;

  /// No description provided for @videoPosition.
  ///
  /// In en, this message translates to:
  /// **'Video position'**
  String get videoPosition;

  /// No description provided for @screens.
  ///
  /// In en, this message translates to:
  /// **'Screens'**
  String get screens;

  /// No description provided for @closeScreens.
  ///
  /// In en, this message translates to:
  /// **'Close screenshots'**
  String get closeScreens;

  /// No description provided for @previousScreen.
  ///
  /// In en, this message translates to:
  /// **'Previous screenshot'**
  String get previousScreen;

  /// No description provided for @nextScreen.
  ///
  /// In en, this message translates to:
  /// **'Next screenshot'**
  String get nextScreen;

  /// No description provided for @screenshotOf.
  ///
  /// In en, this message translates to:
  /// **'Screenshot {number} of {total}'**
  String screenshotOf(int number, int total);

  /// No description provided for @navAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get navAbout;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @navProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get navProjects;

  /// No description provided for @navExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get navExperience;

  /// No description provided for @navSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get navSkills;

  /// No description provided for @navContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get navContact;

  /// No description provided for @availability.
  ///
  /// In en, this message translates to:
  /// **'Open to Flutter roles · Alexandria, Remote'**
  String get availability;

  /// No description provided for @eyebrowAbout.
  ///
  /// In en, this message translates to:
  /// **'The approach'**
  String get eyebrowAbout;

  /// No description provided for @eyebrowProjects.
  ///
  /// In en, this message translates to:
  /// **'Selected work'**
  String get eyebrowProjects;

  /// No description provided for @eyebrowExperience.
  ///
  /// In en, this message translates to:
  /// **'The journey'**
  String get eyebrowExperience;

  /// No description provided for @eyebrowSkills.
  ///
  /// In en, this message translates to:
  /// **'The toolkit'**
  String get eyebrowSkills;

  /// No description provided for @eyebrowContact.
  ///
  /// In en, this message translates to:
  /// **'Let\'s connect'**
  String get eyebrowContact;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @playVideo.
  ///
  /// In en, this message translates to:
  /// **'Play video'**
  String get playVideo;

  /// No description provided for @pauseVideo.
  ///
  /// In en, this message translates to:
  /// **'Pause video'**
  String get pauseVideo;

  /// No description provided for @muteVideo.
  ///
  /// In en, this message translates to:
  /// **'Mute video'**
  String get muteVideo;

  /// No description provided for @unmuteVideo.
  ///
  /// In en, this message translates to:
  /// **'Unmute video'**
  String get unmuteVideo;

  /// No description provided for @closeMenu.
  ///
  /// In en, this message translates to:
  /// **'Close menu'**
  String get closeMenu;

  /// No description provided for @themeToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark theme'**
  String get themeToDark;

  /// No description provided for @themeToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light theme'**
  String get themeToLight;

  /// No description provided for @languageToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'ع'**
  String get languageToggleLabel;

  /// No description provided for @languageToggleTooltip.
  ///
  /// In en, this message translates to:
  /// **'التبديل إلى العربية'**
  String get languageToggleTooltip;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @contactCta.
  ///
  /// In en, this message translates to:
  /// **'Let\'s build something great together.'**
  String get contactCta;

  /// No description provided for @copyEmail.
  ///
  /// In en, this message translates to:
  /// **'Copy email'**
  String get copyEmail;

  /// No description provided for @emailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email copied'**
  String get emailCopied;

  /// No description provided for @sendEmail.
  ///
  /// In en, this message translates to:
  /// **'Send email'**
  String get sendEmail;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @backToTop.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get backToTop;

  /// No description provided for @footerCredit.
  ///
  /// In en, this message translates to:
  /// **'Built with Flutter · © {year}'**
  String footerCredit(int year);

  /// No description provided for @projectComingSoon.
  ///
  /// In en, this message translates to:
  /// **'The page for {slug} is coming soon.'**
  String projectComingSoon(String slug);

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist.'**
  String get notFoundBody;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backHome;

  /// No description provided for @heroRoleMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile App Developer'**
  String get heroRoleMobile;

  /// No description provided for @heroRoleCrossPlatform.
  ///
  /// In en, this message translates to:
  /// **'Cross-platform Specialist'**
  String get heroRoleCrossPlatform;

  /// No description provided for @heroRoleCleanCode.
  ///
  /// In en, this message translates to:
  /// **'Clean Code Advocate'**
  String get heroRoleCleanCode;

  /// No description provided for @viewProjects.
  ///
  /// In en, this message translates to:
  /// **'View projects'**
  String get viewProjects;

  /// No description provided for @downloadResume.
  ///
  /// In en, this message translates to:
  /// **'Download resume'**
  String get downloadResume;

  /// No description provided for @github.
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get github;

  /// No description provided for @linkedin.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn'**
  String get linkedin;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @capabilityArchitectureTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean Architecture'**
  String get capabilityArchitectureTitle;

  /// No description provided for @capabilityArchitectureBody.
  ///
  /// In en, this message translates to:
  /// **'Feature-first modules with clear layers, testable use cases and dependency injection.'**
  String get capabilityArchitectureBody;

  /// No description provided for @capabilityReleasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Store releases'**
  String get capabilityReleasesTitle;

  /// No description provided for @capabilityReleasesBody.
  ///
  /// In en, this message translates to:
  /// **'Release updates to Play Console and App Store Connect, gated by CI.'**
  String get capabilityReleasesBody;

  /// No description provided for @capabilityMediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Media & FFmpeg'**
  String get capabilityMediaTitle;

  /// No description provided for @capabilityMediaBody.
  ///
  /// In en, this message translates to:
  /// **'On-device video and audio editing with FFmpeg, CameraX and custom pipelines.'**
  String get capabilityMediaBody;

  /// No description provided for @featuredProjects.
  ///
  /// In en, this message translates to:
  /// **'Featured Projects'**
  String get featuredProjects;

  /// No description provided for @moreProjects.
  ///
  /// In en, this message translates to:
  /// **'More Projects'**
  String get moreProjects;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @changeView.
  ///
  /// In en, this message translates to:
  /// **'Change view'**
  String get changeView;

  /// No description provided for @viewGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get viewGrid;

  /// No description provided for @viewStack.
  ///
  /// In en, this message translates to:
  /// **'Depth stack'**
  String get viewStack;

  /// No description provided for @viewWall.
  ///
  /// In en, this message translates to:
  /// **'Gallery wall'**
  String get viewWall;

  /// No description provided for @openProject.
  ///
  /// In en, this message translates to:
  /// **'View project: {title}'**
  String openProject(String title);

  /// No description provided for @moreOnGithub.
  ///
  /// In en, this message translates to:
  /// **'More on GitHub'**
  String get moreOnGithub;

  /// No description provided for @viewOnGitHub.
  ///
  /// In en, this message translates to:
  /// **'View on GitHub'**
  String get viewOnGitHub;

  /// No description provided for @viewLive.
  ///
  /// In en, this message translates to:
  /// **'View live site'**
  String get viewLive;

  /// No description provided for @previousProject.
  ///
  /// In en, this message translates to:
  /// **'Previous project'**
  String get previousProject;

  /// No description provided for @nextProject.
  ///
  /// In en, this message translates to:
  /// **'Next project'**
  String get nextProject;

  /// No description provided for @projectPosition.
  ///
  /// In en, this message translates to:
  /// **'Project {current} of {total}'**
  String projectPosition(int current, int total);

  /// No description provided for @selectVideo.
  ///
  /// In en, this message translates to:
  /// **'Play video {number}'**
  String selectVideo(int number);

  /// No description provided for @featuredProjectsIntro.
  ///
  /// In en, this message translates to:
  /// **'Selected work, presented like plates in a gallery.'**
  String get featuredProjectsIntro;

  /// No description provided for @atAGlance.
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get atAGlance;

  /// No description provided for @whatIOwned.
  ///
  /// In en, this message translates to:
  /// **'What I owned'**
  String get whatIOwned;

  /// No description provided for @technicalNotes.
  ///
  /// In en, this message translates to:
  /// **'Technical notes'**
  String get technicalNotes;

  /// No description provided for @walkthrough.
  ///
  /// In en, this message translates to:
  /// **'Walkthrough'**
  String get walkthrough;

  /// No description provided for @relatedWork.
  ///
  /// In en, this message translates to:
  /// **'Related work'**
  String get relatedWork;

  /// No description provided for @showScreen.
  ///
  /// In en, this message translates to:
  /// **'Show screen {number}'**
  String showScreen(int number);

  /// No description provided for @expandNotes.
  ///
  /// In en, this message translates to:
  /// **'Expand technical notes'**
  String get expandNotes;

  /// No description provided for @collapseNotes.
  ///
  /// In en, this message translates to:
  /// **'Collapse technical notes'**
  String get collapseNotes;

  /// No description provided for @bufferingVideo.
  ///
  /// In en, this message translates to:
  /// **'Buffering video'**
  String get bufferingVideo;

  /// No description provided for @videoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video unavailable'**
  String get videoUnavailable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
