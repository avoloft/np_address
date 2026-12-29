import '../data/nepal_data.dart';
import '../enums/address_language.dart';
import '../models/models.dart';

/// Service for querying Nepal's administrative division data.
///
/// Pure Dart service with no Flutter dependency. It provides type-safe access
/// to Province, Zone, District, and Municipality data with O(1) relationship
/// lookups, search capabilities, and bilingual localization support.
///
/// Calling `NpAddressService()` returns a cached singleton backed by the
/// embedded Nepal dataset. Use [NpAddressService.custom] to parse a custom
/// dataset map.
class NpAddressService {
  static NpAddressService? _defaultInstance;

  /// Cached parsed data.
  late final List<Province> _provinces;
  late final List<Zone> _zones;
  late final List<District> _districts;
  late final List<Municipality> _municipalities;

  /// Lookup maps for O(1) access by ID.
  late final Map<int, Province> _provinceById;
  late final Map<int, Zone> _zoneById;
  late final Map<int, District> _districtById;
  late final Map<int, Municipality> _municipalityById;

  /// Pre-indexed relationship maps for O(1) hierarchical queries.
  late final Map<int, List<District>> _districtsByProvinceId;
  late final Map<int, List<District>> _districtsByZoneId;
  late final Map<int, List<Municipality>> _municipalitiesByDistrictId;

  /// Returns the cached [NpAddressService] for the embedded dataset, or
  /// creates a new instance when custom [data] is provided.
  factory NpAddressService({Map<String, dynamic>? data}) {
    if (data == null) {
      return _defaultInstance ??= NpAddressService._(nepalData);
    }
    return NpAddressService._(data);
  }

  /// Creates an [NpAddressService] backed by a custom [data] map.
  factory NpAddressService.custom(Map<String, dynamic> data) =>
      NpAddressService._(data);

  NpAddressService._(Map<String, dynamic> source) {
    _parseData(source);
  }

  List<dynamic> _readList(
    Map<String, dynamic> source,
    List<String> keys,
    String section,
  ) {
    for (final key in keys) {
      if (source.containsKey(key) && source[key] != null) {
        final value = source[key];
        if (value is List<dynamic>) return value;
        throw FormatException(
          'NpAddressService: expected List for "$key", got ${value.runtimeType}.',
        );
      }
    }
    throw FormatException(
      'NpAddressService: missing required "$section" list (${keys.join(' or ')}).',
    );
  }

  T _parseItem<T>(
      dynamic raw, T Function(Map<String, dynamic>) fromJson, String section) {
    if (raw is! Map<String, dynamic>) {
      throw FormatException(
        'NpAddressService: expected Map in "$section", got ${raw.runtimeType}.',
      );
    }
    return fromJson(raw);
  }

  void _parseData(Map<String, dynamic> source) {
    final provincesList =
        _readList(source, const ['provinces', 'province'], 'provinces');
    _provinces = List.unmodifiable(
      provincesList.map((e) => _parseItem(e, Province.fromJson, 'provinces')),
    );

    final zonesList = _readList(source, const ['zones', 'zone'], 'zones');
    _zones = List.unmodifiable(
      zonesList.map((e) => _parseItem(e, Zone.fromJson, 'zones')),
    );

    final districtsList =
        _readList(source, const ['districts', 'district'], 'districts');
    _districts = List.unmodifiable(
      districtsList.map((e) => _parseItem(e, District.fromJson, 'districts')),
    );

    final municipalitiesList = _readList(
      source,
      const ['municipalities', 'municipality', 'localLevel'],
      'municipalities',
    );
    _municipalities = List.unmodifiable(
      municipalitiesList
          .map((e) => _parseItem(e, Municipality.fromJson, 'municipalities')),
    );

    _provinceById = {for (final p in _provinces) p.id: p};
    _zoneById = {for (final z in _zones) z.id: z};
    _districtById = {for (final d in _districts) d.id: d};
    _municipalityById = {for (final m in _municipalities) m.id: m};

    _districtsByProvinceId =
        _groupUnmodifiable(_districts, (d) => d.provinceId);
    _districtsByZoneId = _groupUnmodifiable(_districts, (d) => d.zoneId);
    _municipalitiesByDistrictId =
        _groupUnmodifiable(_municipalities, (m) => m.districtId);
  }

  Map<int, List<T>> _groupUnmodifiable<T>(
    List<T> items,
    int Function(T) keySelector,
  ) {
    final grouped = <int, List<T>>{};
    for (final item in items) {
      grouped.putIfAbsent(keySelector(item), () => <T>[]).add(item);
    }
    return {
      for (final entry in grouped.entries)
        entry.key: List<T>.unmodifiable(entry.value),
    };
  }

  // ---------------------------------------------------------------------------
  // All data accessors
  // ---------------------------------------------------------------------------

  /// Returns all 7 provinces of Nepal.
  List<Province> get provinces => _provinces;

  /// Returns all 14 historical zones of Nepal.
  List<Zone> get zones => _zones;

  /// Returns all 77 districts of Nepal.
  List<District> get districts => _districts;

  /// Returns all 753 municipalities (local levels) of Nepal.
  List<Municipality> get municipalities => _municipalities;

  // ---------------------------------------------------------------------------
  // Lookup by ID
  // ---------------------------------------------------------------------------

  /// Returns the [Province] with the given [id], or `null` if not found.
  Province? getProvinceById(int id) => _provinceById[id];

  /// Returns the [Zone] with the given [id], or `null` if not found.
  Zone? getZoneById(int id) => _zoneById[id];

  /// Returns the [District] with the given [id], or `null` if not found.
  District? getDistrictById(int id) => _districtById[id];

  /// Returns the [Municipality] with the given [id], or `null` if not found.
  Municipality? getMunicipalityById(int id) => _municipalityById[id];

  // ---------------------------------------------------------------------------
  // Relationship queries (O(1))
  // ---------------------------------------------------------------------------

  /// Returns all districts that belong to the province with [provinceId].
  List<District> getDistrictsByProvince(int provinceId) =>
      _districtsByProvinceId[provinceId] ?? const [];

  /// Returns all districts that belong to the zone with [zoneId].
  List<District> getDistrictsByZone(int zoneId) =>
      _districtsByZoneId[zoneId] ?? const [];

  /// Returns all municipalities in the district with [districtId].
  List<Municipality> getMunicipalitiesByDistrict(int districtId) =>
      _municipalitiesByDistrictId[districtId] ?? const [];

  // ---------------------------------------------------------------------------
  // Lookup & Search
  // ---------------------------------------------------------------------------

  T? _findByName<T extends NpAdminEntity>(List<T> items, String name) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final item in items) {
      if (item.name.toLowerCase() == normalized) return item;
    }
    return null;
  }

  T? _findByNameNp<T extends NpAdminEntity>(List<T> items, String nameNp) {
    final normalized = nameNp.trim();
    if (normalized.isEmpty) return null;
    for (final item in items) {
      if (item.nameNp == normalized) return item;
    }
    return null;
  }

  /// Returns the [Province] matching the given English [name], or `null`.
  Province? getProvinceByName(String name) => _findByName(_provinces, name);

  /// Returns the [Province] matching the given Nepali [nameNp], or `null`.
  Province? getProvinceByNameNp(String nameNp) =>
      _findByNameNp(_provinces, nameNp);

  /// Returns the [District] matching the given English [name], or `null`.
  District? getDistrictByName(String name) => _findByName(_districts, name);

  /// Returns the [District] matching the given Nepali [nameNp], or `null`.
  District? getDistrictByNameNp(String nameNp) =>
      _findByNameNp(_districts, nameNp);

  /// Returns the [Municipality] matching the given English [name], or `null`.
  Municipality? getMunicipalityByName(String name) =>
      _findByName(_municipalities, name);

  /// Returns the [Municipality] matching the given Nepali [nameNp], or `null`.
  Municipality? getMunicipalityByNameNp(String nameNp) =>
      _findByNameNp(_municipalities, nameNp);

  /// Searches [items] by English or Nepali name, ranking prefix matches first.
  List<T> searchEntities<T extends NpAdminEntity>(
    Iterable<T> items,
    String query,
  ) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return List<T>.unmodifiable(items);

    final prefixMatches = <T>[];
    final containsMatches = <T>[];
    for (final item in items) {
      final en = item.name.toLowerCase();
      final np = item.nameNp.toLowerCase();
      if (en.startsWith(normalized) || np.startsWith(normalized)) {
        prefixMatches.add(item);
      } else if (en.contains(normalized) || np.contains(normalized)) {
        containsMatches.add(item);
      }
    }
    return List<T>.unmodifiable([...prefixMatches, ...containsMatches]);
  }

  /// Searches provinces matching [query] in English or Nepali.
  List<Province> searchProvinces(String query) =>
      searchEntities(_provinces, query);

  /// Searches historical zones matching [query] in English or Nepali.
  List<Zone> searchZones(String query) => searchEntities(_zones, query);

  /// Searches districts matching [query], optionally scoped to [provinceId] or [zoneId].
  List<District> searchDistricts(
    String query, {
    int? provinceId,
    int? zoneId,
  }) {
    Iterable<District> source = _districts;
    if (provinceId != null) {
      source = getDistrictsByProvince(provinceId);
    } else if (zoneId != null) {
      source = getDistrictsByZone(zoneId);
    }
    return searchEntities(source, query);
  }

  /// Searches municipalities matching [query], optionally scoped to [districtId].
  List<Municipality> searchMunicipalities(String query, {int? districtId}) {
    final source = districtId != null
        ? getMunicipalitiesByDistrict(districtId)
        : _municipalities;
    return searchEntities(source, query);
  }

  /// Helper to get formatted display name based on [AddressLanguage].
  String getDisplayName(dynamic item, AddressLanguage language) {
    if (item is NpAdminEntity) {
      return item.displayName(language);
    }
    return item.toString();
  }

  // ---------------------------------------------------------------------------
  // Traversal helpers
  // ---------------------------------------------------------------------------

  /// Returns the [Province] that the given [district] belongs to.
  Province? getProvinceForDistrict(District district) =>
      _provinceById[district.provinceId];

  /// Returns the [Zone] that the given [district] belongs to.
  Zone? getZoneForDistrict(District district) => _zoneById[district.zoneId];

  /// Returns the [District] that the given [municipality] belongs to.
  District? getDistrictForMunicipality(Municipality municipality) =>
      _districtById[municipality.districtId];

  /// Generates a list of [Ward] numbers for a municipality.
  List<Ward> getWardsForMunicipality(int municipalityId, int wardCount) =>
      List.generate(
        wardCount,
        (i) => Ward(number: i + 1, municipalityId: municipalityId),
        growable: false,
      );
}
