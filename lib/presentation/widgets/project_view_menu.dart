import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/app_scope.dart';
import '../../core/project_view/project_view_controller.dart';
import '../../l10n/app_localizations.dart';

/// The "Change view" button in the Featured Projects header.
///
/// The menu offers the three displays and puts a check on the current one.
/// The choice is remembered by [ProjectViewController], so it survives a
/// reload.
class ProjectViewMenu extends StatefulWidget {
  const ProjectViewMenu({super.key});

  @override
  State<ProjectViewMenu> createState() => _ProjectViewMenuState();
}

class _ProjectViewMenuState extends State<ProjectViewMenu> {
  /// The button's own focus node, so the focus comes back to the button when
  /// the menu closes.
  final FocusNode _buttonFocus = FocusNode();

  /// One focus node per view, so the menu can be walked with the arrow keys.
  final Map<ProjectView, FocusNode> _itemFocus = {
    for (final view in ProjectView.values)
      view: FocusNode(debugLabel: 'project-view-${view.name}'),
  };

  @override
  void dispose() {
    _buttonFocus.dispose();
    for (final node in _itemFocus.values) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final projectView = AppScope.of(context).projectView;
    // The check sits in the same slot on every row, so the names line up.
    final iconSize = IconTheme.of(context).size ?? 24.0;

    return ValueListenableBuilder<ProjectView>(
      valueListenable: projectView,
      builder: (context, view, _) => MenuAnchor(
        childFocusNode: _buttonFocus,
        onOpen: () {
          // The anchor keeps the focus when the menu opens, so the arrow keys
          // would walk the page instead of the menu. Move the focus into the
          // menu, on the first view.
          SchedulerBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _itemFocus[ProjectView.values.first]?.requestFocus();
            }
          });
        },
        builder: (context, menu, child) => OutlinedButton.icon(
          key: const ValueKey('project-view-button'),
          focusNode: _buttonFocus,
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.dashboard_customize_outlined),
          label: Text(l10n.changeView),
        ),
        menuChildren: [
          for (final option in ProjectView.values)
            Semantics(
              key: ValueKey('project-view-${option.name}'),
              selected: option == view,
              child: MenuItemButton(
                focusNode: _itemFocus[option],
                leadingIcon: option == view
                    ? const Icon(Icons.check_rounded)
                    : SizedBox.square(dimension: iconSize),
                onPressed: () => projectView.select(option),
                child: Text(_labelOf(l10n, option)),
              ),
            ),
        ],
      ),
    );
  }
}

String _labelOf(AppLocalizations l10n, ProjectView view) => switch (view) {
  ProjectView.grid => l10n.viewGrid,
  ProjectView.stack => l10n.viewStack,
  ProjectView.wall => l10n.viewWall,
};
