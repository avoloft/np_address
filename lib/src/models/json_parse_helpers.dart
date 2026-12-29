/// Internal JSON parsing helpers that throw descriptive [FormatException]s.
int parseRequiredInt(
  Map<String, dynamic> json,
  List<String> keys,
  String entityName,
) {
  for (final key in keys) {
    if (json.containsKey(key) && json[key] != null) {
      final value = json[key];
      if (value is int) return value;
      throw FormatException(
        '$entityName: expected int for "$key", got ${value.runtimeType}.',
      );
    }
  }
  throw FormatException(
    '$entityName: missing required int key (${keys.join(' or ')}).',
  );
}

String parseRequiredString(
  Map<String, dynamic> json,
  List<String> keys,
  String entityName,
) {
  for (final key in keys) {
    if (json.containsKey(key) && json[key] != null) {
      final value = json[key];
      if (value is String) return value;
      throw FormatException(
        '$entityName: expected String for "$key", got ${value.runtimeType}.',
      );
    }
  }
  throw FormatException(
    '$entityName: missing required String key (${keys.join(' or ')}).',
  );
}
