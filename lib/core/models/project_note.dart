import 'localized_text.dart';

/// One Technical-notes entry: a title and a paragraph, in both languages.
class ProjectNote {
  const ProjectNote({required this.title, required this.body});

  /// Parses `{"en": {"title": "...", "body": "..."}, "ar": {...}}`.
  factory ProjectNote.fromJson(
    Object? json, {
    required String where,
  }) {
    if (json is! Map<String, dynamic>) {
      throw FormatException(
        '$where: a note must be an object with "en" and "ar"',
      );
    }
    final en = json['en'];
    if (en is! Map<String, dynamic>) {
      throw FormatException('$where: a note is missing its "en" object');
    }
    final ar = json['ar'];
    if (ar != null && ar is! Map<String, dynamic>) {
      throw FormatException('$where: a note "ar" must be an object');
    }
    return ProjectNote(
      title: _part(en['title'], ar?['title'], where, 'title'),
      body: _part(en['body'], ar?['body'], where, 'body'),
    );
  }

  static LocalizedText _part(
    Object? en,
    Object? ar,
    String where,
    String field,
  ) {
    if (en is! String) {
      throw FormatException('$where: "$field" is missing');
    }
    if (ar != null && ar is! String) {
      throw FormatException('$where: "$field" must be a string');
    }
    return LocalizedText(en: en, ar: ar as String?);
  }

  final LocalizedText title;
  final LocalizedText body;
}
