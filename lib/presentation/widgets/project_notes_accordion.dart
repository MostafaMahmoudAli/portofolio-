import 'package:flutter/material.dart';

import '../../core/models/project_note.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';

/// The collapsible "Technical notes" block.
///
/// The page can go deep without burying the story: the notes stay folded
/// away until the reader asks for them. The whole header row is the target,
/// not just the chevron, and it is at least 44 px tall.
class ProjectNotesAccordion extends StatefulWidget {
  const ProjectNotesAccordion({super.key, required this.notes});

  final List<ProjectNote> notes;

  @override
  State<ProjectNotesAccordion> createState() => _ProjectNotesAccordionState();
}

class _ProjectNotesAccordionState extends State<ProjectNotesAccordion> {
  final _focusNode = FocusNode();
  bool _open = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.notes.isEmpty) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 240);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        // A focused header shows the mint ring, so keyboard users can see
        // where they are.
        border: Border.all(
          color: _focused ? palette.accentInk : palette.surfaceBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            label: _open ? l10n.collapseNotes : l10n.expandNotes,
            child: Focus(
              focusNode: _focusNode,
              onFocusChange: (value) => setState(() => _focused = value),
              child: InkWell(
                onTap: () => setState(() => _open = !_open),
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.technicalNotes,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 16,
                              color: palette.text,
                            ),
                          ),
                        ),
                        AnimatedRotation(
                          turns: _open ? 0.5 : 0,
                          duration: duration,
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: palette.accentInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Under reduced motion the body is simply there or not there: an
          // AnimatedSize with a zero duration still re-dirties itself while
          // it is being laid out.
          if (reduceMotion)
            _notesBody(palette, theme, locale)
          else
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional.topStart,
              child: _notesBody(palette, theme, locale),
            ),
        ],
      ),
    );
  }

  /// The folded notes, or nothing at all when the accordion is closed.
  Widget _notesBody(AppPalette palette, ThemeData theme, Locale locale) => _open
      ? Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 0, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, note) in widget.notes.indexed) ...[
                if (i > 0) const SizedBox(height: 16),
                Text(
                  note.title.of(locale),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: palette.accentInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  note.body.of(locale),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    height: 1.5,
                    color: palette.mutedText,
                  ),
                ),
              ],
            ],
          ),
        )
      : const SizedBox.shrink();
}
