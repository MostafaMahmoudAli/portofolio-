import 'package:flutter/material.dart';

import '../../core/models/localized_pair.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/breakpoints.dart';

/// The metadata strip: a label over a value per column, separated by hairline
/// rules.
///
/// It replaces a row of chips, because these are facts, not tags. On a phone
/// the columns become a two-column grid without the vertical rules, which do
/// not fit.
class ProjectFactsStrip extends StatelessWidget {
  const ProjectFactsStrip({super.key, required this.facts});

  final List<LocalizedPair> facts;

  @override
  Widget build(BuildContext context) {
    if (facts.isEmpty) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final phone = ScreenSize.of(context) == ScreenSize.phone;

    Widget column(LocalizedPair fact, {EdgeInsetsDirectional? padding}) =>
        Padding(
          padding: padding ?? EdgeInsetsDirectional.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fact.label.of(locale).toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  color: palette.mutedText,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                fact.value.of(locale),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  height: 1.3,
                  color: palette.text,
                ),
              ),
            ],
          ),
        );

    final content = phone
        ? LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 18) / 2;
              return Wrap(
                spacing: 18,
                runSpacing: 18,
                children: [
                  for (final fact in facts)
                    SizedBox(width: width, child: column(fact)),
                ],
              );
            },
          )
        : IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < facts.length; i++) ...[
                  if (i > 0)
                    Container(
                      width: 1,
                      height: 34,
                      color: palette.surfaceBorder,
                    ),
                  Expanded(
                    child: column(
                      facts[i],
                      padding: EdgeInsetsDirectional.only(
                        start: i == 0 ? 0 : 18,
                        end: i == facts.length - 1 ? 0 : 18,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: palette.surfaceBorder),
          bottom: BorderSide(color: palette.surfaceBorder),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: content,
      ),
    );
  }
}
