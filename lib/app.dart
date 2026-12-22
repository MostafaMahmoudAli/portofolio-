import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'core/app_scope.dart';
import 'core/data/content.dart';
import 'core/localization/locale_controller.dart';
import 'core/project_view/project_view_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'l10n/app_localizations.dart';
import 'presentation/widgets/language_flip.dart';
import 'presentation/widgets/theme_reveal.dart';

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({
    super.key,
    required this.content,
    required this.themeController,
    required this.localeController,
    required this.projectViewController,
  });

  final Content content;
  final ThemeController themeController;
  final LocaleController localeController;
  final ProjectViewController projectViewController;

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      content: widget.content,
      theme: widget.themeController,
      locale: widget.localeController,
      projectView: widget.projectViewController,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.themeController,
          widget.localeController,
        ]),
        builder: (context, _) {
          final locale = widget.localeController.value;
          return MaterialApp.router(
            onGenerateTitle: (context) => AppScope.of(
              context,
            ).content.profile.pageTitleOf(Localizations.localeOf(context)),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(Brightness.light, locale),
            darkTheme: AppTheme.build(Brightness.dark, locale),
            themeMode: widget.themeController.value,
            themeAnimationDuration: Duration.zero,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: _router,
            // The shared background stays still while the page flips over it.
            builder: (context, child) => ThemeReveal(
              child: ColoredBox(
                color: AppPalette.of(context).background,
                child: LanguageFlip(child: _MinWidth(child: child!)),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Lays the app out at 320 px or more and scales it down to a narrower window.
///
/// No row can fit a window squeezed to a sliver, and a 280 px fold phone still
/// gets the whole page.
class _MinWidth extends StatelessWidget {
  const _MinWidth({required this.child});

  static const _min = 320.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // At least 1 px, so a window of no width does not divide by zero.
    final scale = math.min(1.0, math.max(1.0, media.size.width) / _min);
    final size = Size(
      math.max(_min, media.size.width),
      media.size.height / scale,
    );
    // Always the same tree, so crossing 320 px keeps the page and its scroll.
    return FittedBox(
      alignment: Alignment.topCenter,
      child: SizedBox.fromSize(
        size: size,
        child: MediaQuery(
          data: media.copyWith(size: size),
          child: child,
        ),
      ),
    );
  }
}
