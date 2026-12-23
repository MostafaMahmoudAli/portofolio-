import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the Featured Projects section is displayed.
///
/// The order is the order the views are offered in: Grid, Depth stack, Gallery
/// wall.
enum ProjectView { grid, stack, wall }

/// Starts from the saved choice, or the gallery wall when there is none.
class ProjectViewController extends ValueNotifier<ProjectView> {
  ProjectViewController(this._prefs) : super(_read(_prefs));

  static const _key = 'projectView';
  final SharedPreferences _prefs;

  /// A saved name this version does not know falls back to the wall, so an
  /// older or newer saved value never crashes the app.
  static ProjectView _read(SharedPreferences prefs) =>
      ProjectView.values.asNameMap()[prefs.getString(_key)] ?? ProjectView.wall;

  /// Switches to [view] and remembers the choice.
  void select(ProjectView view) {
    value = view;
    _prefs.setString(_key, view.name);
  }
}
