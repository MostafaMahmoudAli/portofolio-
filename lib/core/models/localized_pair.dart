import 'localized_text.dart';

/// A label/value pair in both site languages.
///
/// Used for the metadata strips: a fact row ("Role" / "Flutter Developer")
/// and a stat ("23" / "modules") are the same shape, so they share one type.
class LocalizedPair {
  const LocalizedPair({required this.label, required this.value});

  /// Parses `{"en": {"label": "...", "value": "..."}, "ar": {...}}`.
  factory LocalizedPair.fromJson(
    Object? json, {
    required String where,
  }) {
    if (json is! Map<String, dynamic>) {
      throw FormatException(
        '$where: a pair must be an object with "en" and "ar"',
      );
    }
    final en = json['en'];
    if (en is! Map<String, dynamic>) {
      throw FormatException('$where: a pair is missing its "en" object');
    }
    final ar = json['ar'];
    if (ar != null && ar is! Map<String, dynamic>) {
      throw FormatException('$where: a pair "ar" must be an object');
    }
    return LocalizedPair(
      label: _part(en['label'], ar?['label'], where, 'label'),
      value: _part(en['value'], ar?['value'], where, 'value'),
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

  /// The small uppercase caption.
  final LocalizedText label;

  /// The value it describes.
  final LocalizedText value;
}
