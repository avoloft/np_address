## 1.2.0

* **Service & Performance**:
  * Cached default `NpAddressService()` as a singleton and added `NpAddressService.custom(data)` for custom datasets.
  * Pre-indexed relationship maps for `O(1)` `getDistrictsByProvince`, `getDistrictsByZone`, and `getMunicipalitiesByDistrict` lookups.
  * Added prefix-ranked bilingual search APIs: `searchProvinces`, `searchZones`, `searchDistricts`, `searchMunicipalities`, and `searchEntities`.
* **Models & Validation**:
  * Added shared `NpAdminEntity` interface and `NpAdminEntityMixin` across `Province`, `Zone`, `District`, and `Municipality`.
  * Hardened `fromJson` and dataset parsing with descriptive `FormatException` errors.
* **Widgets & Form Integration**:
  * Added `NpAddressController` and `NpAddressSelection` for programmatic state management and cascading/non-cascading updates.
  * Added native `FormField` validation (`validator`, `autovalidateMode`), `onSelectionChanged`, `onZoneSelected`, and `didUpdateWidget` support to `NpAddressPicker`.
* **Example App, Docs & CI**:
  * Redesigned `example` with a borderless card/field UI, overflow-safe header, and formatted address summary (replacing the raw JSON payload box).
  * Widened Dart SDK constraint to `>=3.3.0 <4.0.0`, added pub.dev `topics` and `screenshots`, shortened `pubspec.yaml` description (149 chars), formatted all Dart sources (`dart format`), and added GitHub Actions CI & `CONTRIBUTING.md`.
  * Expanded test suite to 52 unit and widget tests.

## 1.0.1

* Updated documentation and optimized brand asset sizing.
* Minor formatting and metadata refinements.

## 1.0.0

* Initial stable release of `np_address` by Avoloft Technologies Pvt. Ltd.
* Complete data for 7 Provinces, 14 Zones, 77 Districts, and 753 Municipalities with English & Nepali Unicode support.
* Type-safe immutable data models: `Province`, `Zone`, `District`, `Municipality`, and `Ward`.
* Fast query and lookup service `NpAddressService` with pre-computed lookup indices.
* Configurable Flutter widget `NpAddressPicker` for hierarchical and standalone dropdowns.
* Comprehensive test suite and zero-dependency core architecture.
