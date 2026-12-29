<p align="center">
  <img src="https://raw.githubusercontent.com/avoloft/np_address/main/np_address.webp" height="72" alt="np_address Nepal address picker logo" />
</p>

<h1 align="center">np_address — Nepal Address Picker & Administrative Division Dataset for Flutter & Dart</h1>

<p align="center">
  A modern, type-safe <strong>Nepal administrative division dataset</strong> and customizable <strong>Flutter address picker</strong>. Query, search, validate, and pick Nepal's <strong>7 Provinces</strong>, <strong>14 Zones</strong>, <strong>77 Districts</strong>, <strong>753 Municipalities (Local Levels)</strong>, and <strong>Wards</strong> with full <strong>English &amp; Nepali (नेपाली) Unicode</strong> support.
</p>

<p align="center">
  <a href="https://pub.dev/packages/np_address"><img src="https://img.shields.io/pub/v/np_address.svg" alt="np_address on pub.dev" /></a>
  <a href="test/np_address_test.dart"><img src="https://img.shields.io/badge/tests-52%20passed-brightgreen.svg" alt="52 unit and widget tests passed" /></a>
  <a href="pubspec.yaml"><img src="https://img.shields.io/badge/Dart-%3E%3D3.3.0-blue.svg" alt="Dart >=3.3.0" /></a>
  <a href="pubspec.yaml"><img src="https://img.shields.io/badge/Flutter-%3E%3D3.10.0-02569B.svg" alt="Flutter >=3.10.0" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT" /></a>
</p>

---

## Preview

<p align="center">
  <img src="https://raw.githubusercontent.com/avoloft/np_address/main/screenshots/demo.gif" width="320" alt="np_address Flutter Nepal address picker demo GIF" />
</p>

| Light Mode (Cascading Dropdown) | Searchable District Dialog | Dark Mode |
| :---: | :---: | :---: |
| <img src="https://raw.githubusercontent.com/avoloft/np_address/main/screenshots/preview_light.png" width="240" alt="Light mode Nepal address picker" /> | <img src="https://raw.githubusercontent.com/avoloft/np_address/main/screenshots/preview_dialog.png" width="240" alt="Searchable district dialog in Nepali and English" /> | <img src="https://raw.githubusercontent.com/avoloft/np_address/main/screenshots/preview_dark.png" width="240" alt="Dark mode Nepal address picker" /> |

---

## Why `np_address`?

| Administrative Level | Count | Nepali Term |
| :--- | :---: | :--- |
| **Provinces** | 7 | प्रदेश |
| **Historical Zones** | 14 | अञ्चल |
| **Districts** | 77 | जिल्ला |
| **Municipalities (Local Levels)** | 753 | स्थानीय तह (महानगर, उपमहानगर, नगर, गाउँपालिका) |
| **Wards** | Dynamic | वडा |

- **Complete & Verified Offline Dataset**: Embedded Nepal administrative data — zero network calls or external API keys required.
- **Bilingual Nepali & English Support**: Switch between English (`AddressLanguage.english`), Nepali Unicode (`AddressLanguage.nepali`), or Bilingual (`AddressLanguage.both`).
- **3 Built-in UI Modes**: Inline cascading `dropdown`, searchable `dialog`, and searchable `bottomSheet`.
- **Form Validation & Controller**: Built-in `FormField` validation (`validator`, `autovalidateMode`) and `NpAddressController` for programmatic control.
- **Fast Pure Dart Query Engine**: Cached singleton `NpAddressService` with `O(1)` ID/relationship lookups and prefix-ranked bilingual search (`searchProvinces`, `searchDistricts`, `searchMunicipalities`).
- **Light, Dark & Custom Themes**: Ready-to-use `NpAddressTheme.light()`, `NpAddressTheme.dark()`, or `NpAddressThemeScope`.

---

## Previous vs Current Version

| Feature / Area | Previous Version | Current Version |
| :--- | :--- | :--- |
| **Service Caching** | Re-parsed `nepalData` on every `NpAddressService()` call | Cached singleton by default; `NpAddressService.custom(data)` for custom datasets |
| **Relationship Lookups** | Linear `.where(...)` scans on every query | Pre-indexed `O(1)` maps (`getDistrictsByProvince`, `getDistrictsByZone`, `getMunicipalitiesByDistrict`) |
| **Search API** | Exact-match `get*ByName` only | Prefix-ranked bilingual search (`searchProvinces`, `searchDistricts`, `searchMunicipalities`, `searchZones`) |
| **Model & JSON Safety** | Repeated `switch` blocks & raw `TypeError` casts | Shared `NpAdminEntity` interface/mixin & descriptive `FormatException` validation |
| **State & Form Support** | Internal state only; required `ValueKey` for rebuilds | `NpAddressController`, `didUpdateWidget` support, and native `FormField` `validator` |
| **Example App UI** | Raw JSON `PAYLOAD` box & bordered containers | Borderless card UI, formatted address summary bar, and overflow-safe header |
| **SDK & Pub.dev** | `sdk: ^3.13.7`, no topics/screenshots/CI | `sdk: >=3.3.0 <4.0.0`, pub.dev `topics` & `screenshots`, GitHub Actions CI & `CONTRIBUTING.md` |

---

## Installation

Add `np_address` to your `pubspec.yaml`:

```yaml
dependencies:
  np_address: ^1.1.0
```

Then install it:

```bash
flutter pub get
```

---

## Quick Start (Cascading Picker + Form Validation)

Use `NpAddressPicker` inside any Flutter `Form` with `NpAddressController` for programmatic read/reset and native validation:

```dart
import 'package:flutter/material.dart';
import 'package:np_address/np_address.dart';

class CheckoutAddressForm extends StatefulWidget {
  const CheckoutAddressForm({super.key});

  @override
  State<CheckoutAddressForm> createState() => _CheckoutAddressFormState();
}

class _CheckoutAddressFormState extends State<CheckoutAddressForm> {
  final _formKey = GlobalKey<FormState>();
  final _controller = NpAddressController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          NpAddressPicker(
            controller: _controller,
            language: AddressLanguage.both,
            pickerMode: AddressPickerMode.dropdown,
            validator: (selection) => selection == null || !selection.isComplete
                ? 'Please select province, district, and local level.'
                : null,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final sel = _controller.selection;
                debugPrint('${sel.province?.name} / ${sel.district?.name} / ${sel.municipality?.name}');
              }
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
```

---

## Language Switching

Switch between English, Nepali Unicode (नेपाली), and Bilingual display at any time:

```dart
// 1. English Only: "Bagmati Province"
NpAddressPicker(language: AddressLanguage.english)

// 2. Nepali Only: "बागमती प्रदेश"
NpAddressPicker(language: AddressLanguage.nepali)

// 3. Bilingual (Both): "Bagmati Province (बागमती प्रदेश)"
NpAddressPicker(language: AddressLanguage.both)
```

---

## UI Presentation Modes & Standalone Modals

Switch between `AddressPickerMode.dropdown`, `AddressPickerMode.dialog`, and `AddressPickerMode.bottomSheet`:

```dart
NpAddressPicker(
  pickerMode: AddressPickerMode.bottomSheet,
  language: AddressLanguage.both,
  onSelectionChanged: (selection) {
    print(selection.toJson());
  },
)
```

Or open searchable pickers directly from any button:

```dart
final service = NpAddressService();

// Searchable District Dialog
final district = await showNpAddressDialog<District>(
  context: context,
  title: 'Select District (जिल्ला)',
  items: service.districts,
  language: AddressLanguage.both,
);

// Searchable Municipality Bottom Sheet
final municipality = await showNpAddressBottomSheet<Municipality>(
  context: context,
  title: 'Select Local Level (स्थानीय तह)',
  items: service.municipalities,
  language: AddressLanguage.both,
);
```

---

## Pure Dart Query & Search Service

`NpAddressService` has zero Flutter UI dependencies and can be used in pure Dart backends, CLI tools, or state management layers:

```dart
import 'package:np_address/np_address.dart';

void main() {
  final service = NpAddressService();

  // O(1) hierarchical queries
  final bagmatiDistricts = service.getDistrictsByProvince(3);
  final ktmMunicipalities = service.getMunicipalitiesByDistrict(27);

  // Prefix-ranked bilingual search (English & Nepali)
  final results = service.searchDistricts('kath', provinceId: 3);
  final nepaliSearch = service.searchProvinces('बागमती');

  // ID & Name lookups
  final kathmandu = service.getDistrictById(27);
  final pokhara = service.getMunicipalityByName('Pokhara');
  print(pokhara?.nameNp); // पोखरा

  // Parent traversal
  final province = service.getProvinceForDistrict(kathmandu!);
  print(province?.name); // Bagmati Province
}
```

---

## Custom Theming

Style pickers individually or across your entire app with `NpAddressThemeScope`:

```dart
// 1. Per-widget custom theme
NpAddressPicker(
  theme: NpAddressTheme(
    backgroundColor: const Color(0xFFF8FAFC),
    borderRadius: BorderRadius.circular(10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  ),
)

// 2. Global dark/light theme scope
NpAddressThemeScope(
  theme: NpAddressTheme.dark(),
  child: const CheckoutAddressForm(),
)
```

---

## Contributing & Data Corrections

Contributions are welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for setup instructions, or open a **Data Correction** issue on [GitHub Issues](https://github.com/avoloft/np_address/issues) if you spot any spelling or mapping updates.

---

## License

MIT License. Copyright (c) 2026 Avoloft Technologies Pvt. Ltd. See [LICENSE](LICENSE) for details.
