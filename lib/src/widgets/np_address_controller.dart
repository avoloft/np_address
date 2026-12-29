import 'package:flutter/foundation.dart';

import '../models/models.dart';

/// Immutable snapshot of the currently selected Nepal administrative entities.
@immutable
class NpAddressSelection {
  /// Selected province, if any.
  final Province? province;

  /// Selected historical zone, if any.
  final Zone? zone;

  /// Selected district, if any.
  final District? district;

  /// Selected municipality (local level), if any.
  final Municipality? municipality;

  const NpAddressSelection({
    this.province,
    this.zone,
    this.district,
    this.municipality,
  });

  /// Whether all three federal levels (province, district, municipality) are selected.
  bool get isComplete =>
      province != null && district != null && municipality != null;

  /// Whether no entity is currently selected.
  bool get isEmpty =>
      province == null &&
      zone == null &&
      district == null &&
      municipality == null;

  /// Returns a copy with the specified fields updated.
  NpAddressSelection copyWith({
    Province? province,
    Zone? zone,
    District? district,
    Municipality? municipality,
    bool clearProvince = false,
    bool clearZone = false,
    bool clearDistrict = false,
    bool clearMunicipality = false,
  }) {
    return NpAddressSelection(
      province: clearProvince ? null : (province ?? this.province),
      zone: clearZone ? null : (zone ?? this.zone),
      district: clearDistrict ? null : (district ?? this.district),
      municipality:
          clearMunicipality ? null : (municipality ?? this.municipality),
    );
  }

  /// Serializes the current selection to a JSON-compatible map.
  Map<String, dynamic> toJson() => {
        'province': province?.toJson(),
        'zone': zone?.toJson(),
        'district': district?.toJson(),
        'municipality': municipality?.toJson(),
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NpAddressSelection &&
          province == other.province &&
          zone == other.zone &&
          district == other.district &&
          municipality == other.municipality;

  @override
  int get hashCode => Object.hash(province, zone, district, municipality);

  @override
  String toString() =>
      'NpAddressSelection(province: ${province?.name}, zone: ${zone?.name}, district: ${district?.name}, municipality: ${municipality?.name})';
}

/// Controller for programmatically reading, updating, and clearing [NpAddressPicker].
class NpAddressController extends ChangeNotifier {
  NpAddressSelection _selection;

  /// Creates an [NpAddressController] with an optional initial [selection].
  NpAddressController({NpAddressSelection? initialSelection})
      : _selection = initialSelection ?? const NpAddressSelection();

  /// The current selection snapshot.
  NpAddressSelection get selection => _selection;

  /// Currently selected [Province].
  Province? get province => _selection.province;

  /// Currently selected [Zone].
  Zone? get zone => _selection.zone;

  /// Currently selected [District].
  District? get district => _selection.district;

  /// Currently selected [Municipality].
  Municipality? get municipality => _selection.municipality;

  /// Updates the selected [province] and optionally clears child levels
  /// ([district] and [municipality]) when [cascadeClear] is `true`.
  void setProvince(Province? province, {bool cascadeClear = true}) {
    final next = cascadeClear
        ? NpAddressSelection(
            province: province,
            zone: _selection.zone,
          )
        : _selection.copyWith(
            province: province,
            clearProvince: province == null,
          );
    _updateSelection(next);
  }

  /// Updates the selected [zone].
  void setZone(Zone? zone) {
    _updateSelection(
      _selection.copyWith(zone: zone, clearZone: zone == null),
    );
  }

  /// Updates the selected [district] and optionally clears [municipality]
  /// when [cascadeClear] is `true`.
  void setDistrict(District? district, {bool cascadeClear = true}) {
    final next = cascadeClear
        ? NpAddressSelection(
            province: _selection.province,
            zone: _selection.zone,
            district: district,
          )
        : _selection.copyWith(
            district: district,
            clearDistrict: district == null,
          );
    _updateSelection(next);
  }

  /// Updates the selected [municipality].
  void setMunicipality(Municipality? municipality) {
    _updateSelection(
      _selection.copyWith(
        municipality: municipality,
        clearMunicipality: municipality == null,
      ),
    );
  }

  /// Replaces the entire [selection] at once.
  void setSelection(NpAddressSelection selection) {
    _updateSelection(selection);
  }

  /// Clears all selected values.
  void clear() {
    _updateSelection(const NpAddressSelection());
  }

  void _updateSelection(NpAddressSelection next) {
    if (_selection == next) return;
    _selection = next;
    notifyListeners();
  }
}
