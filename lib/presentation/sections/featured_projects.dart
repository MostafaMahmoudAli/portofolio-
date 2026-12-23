import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../core/project_view/project_view_controller.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/project_view_menu.dart';
import '../widgets/section_title.dart';
import 'featured/depth_stack.dart';
import 'featured/gallery_wall.dart';
import 'featured/project_grid.dart';

/// The Featured Projects section: the header, and the display the visitor
/// chose.
///
/// The three displays live in their own sliver files, and only the chosen one
/// is built, so the landing page never pays for the two it does not show.
/// The header stays outside the switch, so switching the display never moves
/// it.
class FeaturedProjectsSection extends StatelessWidget {
  const FeaturedProjectsSection({super.key, this.headerKey});

  /// Put on the header, which always exists, so nav links can scroll to it.
  final Key? headerKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final featured = [
      ...AppScope.of(context).content.projects.where((p) => p.featured),
    ]..sort((a, b) => a.order.compareTo(b.order));
    final projectView = AppScope.of(context).projectView;

    return SliverPadding(
      // Same 1200 max content width as the other sections.
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: math.max(24, (width - 1200) / 2),
      ),
      sliver: ValueListenableBuilder<ProjectView>(
        valueListenable: projectView,
        builder: (context, view, _) => SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                key: headerKey,
                padding: EdgeInsetsDirectional.only(
                  top: 96,
                  // The depth stack needs the air its design asks for.
                  bottom: view == ProjectView.stack ? 40 : 6,
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    // The title takes only the width it needs: its eyebrow
                    // row would otherwise fill the section and push the
                    // button onto a row of its own.
                    IntrinsicWidth(
                      child: SectionTitle(
                        l10n.featuredProjects,
                        eyebrow: l10n.eyebrowProjects,
                      ),
                    ),
                    const ProjectViewMenu(),
                  ],
                ),
              ),
            ),
            switch (view) {
              ProjectView.grid => ProjectGridView(projects: featured),
              ProjectView.stack => DepthStackView(projects: featured),
              ProjectView.wall => GalleryWallView(projects: featured),
            },
          ],
        ),
      ),
    );
  }
}
