import '../enums/address_language.dart';

/// Common contract for Nepal administrative division entities
/// ([Province], [Zone], [District], and [Municipality]).
abstract interface class NpAdminEntity {
  /// Unique identifier for this administrative entity.
  int get id;

  /// Entity name in English.
  String get name;

  /// Entity name in Nepali (नेपाली).
  String get nameNp;

  /// Returns the formatted display name for the given [language].
  String displayName(AddressLanguage language);
}

/// Shared behavior for [NpAdminEntity] implementations.
mixin NpAdminEntityMixin implements NpAdminEntity {
  @override
  String displayName(AddressLanguage language) {
    switch (language) {
      case AddressLanguage.english:
        return name;
      case AddressLanguage.nepali:
        return nameNp;
      case AddressLanguage.both:
        return '$name ($nameNp)';
    }
  }

  /// Whether this entity matches a trimmed, lowercased search [query].
  bool matchesQuery(String query) {
    if (query.isEmpty) return true;
    return name.toLowerCase().contains(query) ||
        nameNp.toLowerCase().contains(query);
  }
}
