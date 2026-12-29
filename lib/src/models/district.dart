import 'json_parse_helpers.dart';
import 'np_admin_entity.dart';

/// Immutable model representing a District (जिल्ला) of Nepal.
///
/// A District is the second level of administrative division, lying under
/// a [Province] (and historically under a [Zone]). Nepal has 77 districts.
class District with NpAdminEntityMixin {
  /// Unique identifier for this district.
  @override
  final int id;

  /// The zone ID this district historically belongs to.
  final int zoneId;

  /// The province (state) ID this district belongs to.
  final int provinceId;

  /// District name in English.
  @override
  final String name;

  /// District name in Nepali (नेपाली).
  @override
  final String nameNp;

  const District({
    required this.id,
    required this.zoneId,
    required this.provinceId,
    required this.name,
    required this.nameNp,
  });

  /// Creates a [District] from a JSON map.
  ///
  /// Expected keys: `id`, `zone_id` (or `zoneid`), `province_id` (or `stateid`), `name` (or `text`), `name_np` (or `textNP`).
  factory District.fromJson(Map<String, dynamic> json) => District(
        id: parseRequiredInt(json, const ['id'], 'District'),
        zoneId: parseRequiredInt(json, const ['zone_id', 'zoneid'], 'District'),
        provinceId: parseRequiredInt(
          json,
          const ['province_id', 'state_id', 'stateid'],
          'District',
        ),
        name: parseRequiredString(json, const ['name', 'text'], 'District'),
        nameNp: parseRequiredString(
          json,
          const ['name_np', 'nameNp', 'textNP'],
          'District',
        ),
      );

  /// Serializes this [District] to a JSON-compatible map with snake_case keys.
  Map<String, dynamic> toJson() => {
        'id': id,
        'zone_id': zoneId,
        'province_id': provinceId,
        'name': name,
        'name_np': nameNp,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is District && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'District(id: $id, name: $name, nameNp: $nameNp, provinceId: $provinceId)';
}
