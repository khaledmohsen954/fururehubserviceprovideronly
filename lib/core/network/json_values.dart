typedef JsonMap = Map<String, dynamic>;

abstract final class JsonValues {
  static JsonMap object(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : {};
  static JsonMap envelope(Object? value) {
    final outer = object(value);
    final data = outer['data'];
    return data is Map ? object(data) : outer;
  }

  static String? text(Object? value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return value is num ? value.toString() : null;
  }

  static String? label(Object? value, String language) {
    if (value is Map) {
      return text(value[language]) ??
          text(value['ar']) ??
          text(value['en']) ??
          text(value['name']);
    }
    return text(value);
  }

  static bool flag(Object? value) =>
      value == true || value == 1 || value == '1' || value == 'true';
  static num? number(Object? value) =>
      value is num ? value : num.tryParse(text(value) ?? '');
  static List<JsonMap> rows(Object? value) {
    if (value is List) return value.whereType<Map>().map(object).toList();
    if (value is Map && value['data'] != null) return rows(value['data']);
    return [];
  }
}
