import 'json_parse_helpers.dart';
import 'np_admin_entity.dart';

/// Immutable model representing a Province (प्रदेश) of Nepal.
///
/// A Province is the top-level administrative division in Nepal's
/// federal structure. There are currently 7 provinces.
class Province with NpAdminEntityMixin {
  /// Unique identifier for this province.
  @override
  final int id;

  /// Province name in English.
  @override
  final String name;

  /// Province name in Nepali (नेपाली).
  @override
  final String nameNp;

  const Province({
    required this.id,
    required this.name,
    required this.nameNp,
  });

  /// Creates a [Province] from a JSON map.
  ///
  /// Expected keys: `id`, `name` (or `text`), `name_np` (or `textNP`).
  factory Province.fromJson(Map<String, dynamic> json) => Province(
        id: parseRequiredInt(json, const ['id'], 'Province'),
        name: parseRequiredString(json, const ['name', 'text'], 'Province'),
        nameNp: parseRequiredString(
          json,
          const ['name_np', 'nameNp', 'textNP'],
          'Province',
        ),
      );

  /// Serializes this [Province] to a JSON-compatible map with snake_case keys.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'name_np': nameNp,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Province && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Province(id: $id, name: $name, nameNp: $nameNp)';
}
