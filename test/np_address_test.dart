import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:np_address/np_address.dart';

void main() {
  late NpAddressService service;

  setUp(() {
    service = NpAddressService();
  });

  group('NpAddressService', () {
    group('data loading', () {
      test('loads all 7 provinces', () {
        expect(service.provinces.length, 7);
      });

      test('loads all 14 zones', () {
        expect(service.zones.length, 14);
      });

      test('loads all 77 districts', () {
        expect(service.districts.length, 77);
      });

      test('loads 753 municipalities', () {
        expect(service.municipalities.length, 753);
      });
    });

    group('lookup by ID', () {
      test('getProvinceById returns correct province', () {
        final province = service.getProvinceById(3);
        expect(province, isNotNull);
        expect(province!.name, 'Bagmati Province');
        expect(province.nameNp, 'बागमती प्रदेश');
      });

      test('getProvinceById returns null for invalid ID', () {
        expect(service.getProvinceById(99), isNull);
      });

      test('getZoneById returns correct zone', () {
        final zone = service.getZoneById(1);
        expect(zone, isNotNull);
        expect(zone!.name, 'Mechi');
        expect(zone.nameNp, 'मेची');
      });

      test('getDistrictById returns correct district', () {
        final district = service.getDistrictById(27);
        expect(district, isNotNull);
        expect(district!.name, 'Kathmandu');
      });

      test('getMunicipalityById returns correct municipality', () {
        final municipality = service.getMunicipalityById(1);
        expect(municipality, isNotNull);
        expect(municipality!.districtId, 1);
      });
    });

    group('relationship queries', () {
      test(
          'getDistrictsByProvince returns correct count for Province 3 (Bagmati)',
          () {
        final districts = service.getDistrictsByProvince(3);
        expect(districts, isNotEmpty);
        for (final d in districts) {
          expect(d.provinceId, 3);
        }
      });

      test('getDistrictsByProvince returns empty for invalid province', () {
        expect(service.getDistrictsByProvince(99), isEmpty);
      });

      test('getMunicipalitiesByDistrict returns correct items', () {
        final municipalities = service.getMunicipalitiesByDistrict(1);
        expect(municipalities, isNotEmpty);
        for (final m in municipalities) {
          expect(m.districtId, 1);
        }
      });

      test('getDistrictsByZone returns items for zone 5 (Bagmati)', () {
        final districts = service.getDistrictsByZone(5);
        expect(districts, isNotEmpty);
        for (final d in districts) {
          expect(d.zoneId, 5);
        }
      });
    });

    group('lookup by name', () {
      test('getProvinceByName is case-insensitive', () {
        final province = service.getProvinceByName('bagmati province');
        expect(province, isNotNull);
        expect(province!.id, 3);
      });

      test('getProvinceByNameNp returns correct province', () {
        final province = service.getProvinceByNameNp('बागमती प्रदेश');
        expect(province, isNotNull);
        expect(province!.id, 3);
      });

      test('getDistrictByName finds Kathmandu', () {
        final district = service.getDistrictByName('Kathmandu');
        expect(district, isNotNull);
        expect(district!.id, 27);
      });

      test('getDistrictByName returns null for nonexistent name', () {
        expect(service.getDistrictByName('Nonexistent'), isNull);
      });
    });

    group('traversal helpers', () {
      test('getProvinceForDistrict returns correct province', () {
        final kathmandu = service.getDistrictById(27)!;
        final province = service.getProvinceForDistrict(kathmandu);
        expect(province, isNotNull);
        expect(province!.name, 'Bagmati Province');
      });

      test('getZoneForDistrict returns correct zone', () {
        final kathmandu = service.getDistrictById(27)!;
        final zone = service.getZoneForDistrict(kathmandu);
        expect(zone, isNotNull);
        expect(zone!.name, 'Bagmati');
      });

      test('getDistrictForMunicipality returns correct district', () {
        final municipality = service.getMunicipalityById(1)!;
        final district = service.getDistrictForMunicipality(municipality);
        expect(district, isNotNull);
        expect(district!.id, municipality.districtId);
      });

      test('getWardsForMunicipality generates correct ward numbers', () {
        final wards = service.getWardsForMunicipality(1, 10);
        expect(wards.length, 10);
        expect(wards.first.number, 1);
        expect(wards.last.number, 10);
        for (final w in wards) {
          expect(w.municipalityId, 1);
        }
      });
    });
  });

  group('Province model', () {
    test('equality based on id', () {
      const a = Province(id: 1, name: 'A', nameNp: 'ए');
      const b = Province(id: 1, name: 'B', nameNp: 'बी');
      expect(a, equals(b));
    });

    test('fromJson/toJson roundtrip with snake_case', () {
      final json = {
        'id': 1,
        'name': 'Koshi Province',
        'name_np': 'कोशी प्रदेश'
      };
      final province = Province.fromJson(json);
      expect(province.id, 1);
      expect(province.name, 'Koshi Province');
      expect(province.nameNp, 'कोशी प्रदेश');
      expect(province.toJson(), json);
    });

    test('fromJson with legacy keys fallback', () {
      final legacyJson = {
        'id': 1,
        'text': 'Koshi Province',
        'textNP': 'कोशी प्रदेश'
      };
      final province = Province.fromJson(legacyJson);
      expect(province.id, 1);
      expect(province.name, 'Koshi Province');
      expect(province.nameNp, 'कोशी प्रदेश');
    });
  });

  group('Zone model', () {
    test('fromJson/toJson roundtrip with snake_case', () {
      final json = {'id': 1, 'name': 'Mechi', 'name_np': 'मेची'};
      final zone = Zone.fromJson(json);
      expect(zone.id, 1);
      expect(zone.name, 'Mechi');
      expect(zone.nameNp, 'मेची');
      expect(zone.toJson(), json);
    });
  });

  group('District model', () {
    test('fromJson/toJson roundtrip with snake_case', () {
      final json = {
        'id': 27,
        'zone_id': 5,
        'province_id': 3,
        'name': 'Kathmandu',
        'name_np': 'काठमाडौँ',
      };
      final district = District.fromJson(json);
      expect(district.id, 27);
      expect(district.provinceId, 3);
      expect(district.zoneId, 5);
      expect(district.toJson(), json);
    });

    test('fromJson with legacy keys fallback', () {
      final legacyJson = {
        'id': 27,
        'zoneid': 5,
        'stateid': 3,
        'text': 'Kathmandu',
        'textNP': 'काठमाडौँ',
      };
      final district = District.fromJson(legacyJson);
      expect(district.id, 27);
      expect(district.provinceId, 3);
      expect(district.zoneId, 5);
    });
  });

  group('Municipality model', () {
    test('fromJson/toJson roundtrip with snake_case', () {
      final json = {
        'id': 1,
        'district_id': 1,
        'name': 'Aathrai Tribeni Ga. Pa.',
        'name_np': 'आठराई त्रिवेणी गाउँपालिका',
      };
      final municipality = Municipality.fromJson(json);
      expect(municipality.id, 1);
      expect(municipality.districtId, 1);
      expect(municipality.toJson(), json);
    });

    test('fromJson with legacy keys fallback', () {
      final legacyJson = {
        'id': 1,
        'districtid': 1,
        'text': 'Aathrai Tribeni Ga. Pa.',
        'textNP': 'आठराई त्रिवेणी गाउँपालिका',
      };
      final municipality = Municipality.fromJson(legacyJson);
      expect(municipality.id, 1);
      expect(municipality.districtId, 1);
    });
  });

  group('Ward model', () {
    test('equality includes both number and municipalityId', () {
      const a = Ward(number: 1, municipalityId: 1);
      const b = Ward(number: 1, municipalityId: 2);
      expect(a, isNot(equals(b)));
    });

    test('fromJson/toJson roundtrip with snake_case', () {
      final json = {'number': 5, 'municipality_id': 10};
      final ward = Ward.fromJson(json);
      expect(ward.number, 5);
      expect(ward.municipalityId, 10);
      expect(ward.toJson(), json);
    });
  });

  group('AddressLevel enum', () {
    test('has all expected values', () {
      expect(
          AddressLevel.values,
          containsAll([
            AddressLevel.all,
            AddressLevel.province,
            AddressLevel.zone,
            AddressLevel.district,
            AddressLevel.municipality,
            AddressLevel.ward,
          ]));
    });
  });

  group('AddressLanguage enum', () {
    test('has english, nepali, both', () {
      expect(
          AddressLanguage.values,
          containsAll([
            AddressLanguage.english,
            AddressLanguage.nepali,
            AddressLanguage.both,
          ]));
      expect(AddressLanguage.nepali.includesNepali, isTrue);
      expect(AddressLanguage.both.includesEnglish, isTrue);
      expect(AddressLanguage.both.includesNepali, isTrue);
    });

    test('service getDisplayName formats appropriately', () {
      final province = service.getProvinceById(3)!;
      expect(
        service.getDisplayName(province, AddressLanguage.english),
        'Bagmati Province',
      );
      expect(
        service.getDisplayName(province, AddressLanguage.nepali),
        'बागमती प्रदेश',
      );
      expect(
        service.getDisplayName(province, AddressLanguage.both),
        'Bagmati Province (बागमती प्रदेश)',
      );
    });
  });

  group('AddressPickerMode enum', () {
    test('has dropdown, dialog, bottomSheet', () {
      expect(
          AddressPickerMode.values,
          containsAll([
            AddressPickerMode.dropdown,
            AddressPickerMode.dialog,
            AddressPickerMode.bottomSheet,
          ]));
    });
  });

  group('NpAddressService caching, validation, and search', () {
    test('default constructor returns cached singleton instance', () {
      expect(identical(NpAddressService(), NpAddressService()), isTrue);
    });

    test('custom constructor throws FormatException on malformed data', () {
      expect(
        () => NpAddressService.custom({'provinces': 'not-a-list'}),
        throwsFormatException,
      );
      expect(
        () => NpAddressService.custom({
          'provinces': [
            {'id': 'bad-id', 'name': 'Test', 'name_np': 'टेस्ट'},
          ],
          'zones': const [],
          'districts': const [],
          'municipalities': const [],
        }),
        throwsFormatException,
      );
    });

    test(
        'searchProvinces and searchDistricts support English, Nepali, and scoping',
        () {
      final bagmati = service.searchProvinces('bagmati');
      expect(bagmati.length, 1);
      expect(bagmati.first.id, 3);

      final bagmatiNp = service.searchProvinces('बागमती');
      expect(bagmatiNp.length, 1);
      expect(bagmatiNp.first.id, 3);

      final ktmScoped = service.searchDistricts('kath', provinceId: 3);
      expect(ktmScoped.any((d) => d.id == 27), isTrue);

      final ktmWrongProvince = service.searchDistricts('kath', provinceId: 1);
      expect(ktmWrongProvince, isEmpty);
    });

    test('searchMunicipalities scopes by districtId', () {
      final ktmMunis =
          service.searchMunicipalities('kathmandu', districtId: 27);
      expect(ktmMunis, isNotEmpty);
      expect(ktmMunis.every((m) => m.districtId == 27), isTrue);
    });
  });

  group('NpAddressController and NpAddressPicker', () {
    test('NpAddressController cascades and clears selections', () {
      final controller = NpAddressController();
      final province = service.getProvinceById(3)!;
      final district = service.getDistrictById(27)!;
      final municipality = service.getMunicipalitiesByDistrict(27).first;

      controller.setProvince(province);
      controller.setDistrict(district);
      controller.setMunicipality(municipality);
      expect(controller.selection.isComplete, isTrue);

      controller.setProvince(service.getProvinceById(1));
      expect(controller.district, isNull);
      expect(controller.municipality, isNull);
      expect(controller.selection.isComplete, isFalse);

      controller.clear();
      expect(controller.selection.isEmpty, isTrue);
    });

    testWidgets(
        'NpAddressPicker supports Form validation and controller updates',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = NpAddressController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: NpAddressPicker(
                controller: controller,
                addressLevel: AddressLevel.province,
                validator: (selection) =>
                    selection?.province == null ? 'Province is required' : null,
              ),
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Province is required'), findsOneWidget);

      controller.setProvince(service.getProvinceById(3));
      await tester.pump();

      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Province is required'), findsNothing);
    });
  });

  group('Dataset integrity audit', () {
    test('all entities have unique IDs and non-empty English/Nepali names', () {
      expect(service.provinces.map((e) => e.id).toSet().length, 7);
      expect(service.zones.map((e) => e.id).toSet().length, 14);
      expect(service.districts.map((e) => e.id).toSet().length, 77);
      expect(service.municipalities.map((e) => e.id).toSet().length, 753);

      for (final entity in <NpAdminEntity>[
        ...service.provinces,
        ...service.zones,
        ...service.districts,
        ...service.municipalities,
      ]) {
        expect(entity.name.trim(), isNotEmpty);
        expect(entity.nameNp.trim(), isNotEmpty);
      }
    });

    test('every district and municipality has valid parent references', () {
      for (final d in service.districts) {
        expect(service.getProvinceForDistrict(d), isNotNull);
        expect(service.getZoneForDistrict(d), isNotNull);
      }
      for (final m in service.municipalities) {
        expect(service.getDistrictForMunicipality(m), isNotNull);
      }
    });
  });

  group('Edge cases: lookups, search, JSON, and selection', () {
    test('empty or whitespace name lookups return null', () {
      expect(service.getProvinceByName(''), isNull);
      expect(service.getProvinceByName('   '), isNull);
      expect(service.getDistrictByNameNp('  '), isNull);
      expect(service.getMunicipalityByName(''), isNull);
    });

    test('searchZones, zone-scoped searchDistricts, and prefix ranking', () {
      final zones = service.searchZones('bag');
      expect(zones.any((z) => z.name == 'Bagmati'), isTrue);

      final zoneDistricts = service.searchDistricts('', zoneId: 5);
      expect(zoneDistricts, isNotEmpty);
      expect(zoneDistricts.every((d) => d.zoneId == 5), isTrue);

      // Prefix match ('Kathmandu') should rank before contains-only matches.
      final ranked = service.searchDistricts('kath');
      expect(ranked.first.name.toLowerCase().startsWith('kath'), isTrue);
    });

    test('getWardsForMunicipality handles zero ward count', () {
      expect(service.getWardsForMunicipality(1, 0), isEmpty);
    });

    test('Zone.fromJson legacy keys and model FormatException checks', () {
      final zone = Zone.fromJson({'id': 1, 'text': 'Mechi', 'textNP': 'मेची'});
      expect(zone.name, 'Mechi');
      expect(zone.nameNp, 'मेची');

      expect(
        () => Province.fromJson({'id': 1, 'name': 'OnlyEn'}),
        throwsFormatException,
      );
      expect(
        () => District.fromJson({
          'id': 1,
          'zone_id': 'bad',
          'province_id': 1,
          'name': 'D',
          'name_np': 'डी',
        }),
        throwsFormatException,
      );
      expect(
        () => Municipality.fromJson({'id': 1, 'district_id': 1}),
        throwsFormatException,
      );
    });

    test(
        'NpAddressSelection copyWith, toJson, equality, and controller non-cascade',
        () {
      final p3 = service.getProvinceById(3)!;
      final d27 = service.getDistrictById(27)!;
      final z5 = service.getZoneById(5)!;

      final s1 = NpAddressSelection(province: p3, zone: z5, district: d27);
      final s2 = s1.copyWith(clearDistrict: true);
      expect(s2.province, p3);
      expect(s2.district, isNull);
      expect(s1.toJson()['province'], isNotNull);
      expect(s1 == NpAddressSelection(province: p3, zone: z5, district: d27),
          isTrue);
      expect(
        s1.hashCode,
        NpAddressSelection(province: p3, zone: z5, district: d27).hashCode,
      );

      final controller = NpAddressController(initialSelection: s1);
      var notifications = 0;
      controller.addListener(() => notifications++);

      // Setting identical selection is a no-op.
      controller.setSelection(s1);
      expect(notifications, 0);

      // Non-cascading province update preserves district.
      controller.setProvince(service.getProvinceById(1), cascadeClear: false);
      expect(controller.district, d27);
      expect(notifications, 1);
    });
  });

  group('NpAddressPicker widget modes, cascading, and theming', () {
    testWidgets('AddressLevel.all cascades and resets child levels',
        (tester) async {
      final controller = NpAddressController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NpAddressPicker(
              controller: controller,
              language: AddressLanguage.english,
            ),
          ),
        ),
      );

      // Select Bagmati Province
      await tester.tap(find.byType(DropdownButton<String?>).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bagmati Province').last);
      await tester.pumpAndSettle();
      expect(controller.province?.id, 3);

      // Select Kathmandu District
      await tester.tap(find.byType(DropdownButton<String?>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kathmandu').last);
      await tester.pumpAndSettle();
      expect(controller.district?.id, 27);

      // Switch to Koshi Province -> district & municipality clear
      await tester.tap(find.byType(DropdownButton<String?>).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Koshi Province').last);
      await tester.pumpAndSettle();
      expect(controller.province?.id, 1);
      expect(controller.district, isNull);
      expect(controller.municipality, isNull);
    });

    testWidgets(
        'AddressLevel.zone and dynamic language update without ValueKey',
        (tester) async {
      Zone? selectedZone;
      AddressLanguage lang = AddressLanguage.english;

      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () =>
                        setState(() => lang = AddressLanguage.nepali),
                    child: const Text('SwitchToNepali'),
                  ),
                  NpAddressPicker(
                    addressLevel: AddressLevel.zone,
                    language: lang,
                    onZoneSelected: (z) => selectedZone = z,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Zone'), findsOneWidget);
      await tester.tap(find.byType(DropdownButton<String?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mechi').last);
      await tester.pumpAndSettle();
      expect(selectedZone?.id, 1);

      await tester.tap(find.text('SwitchToNepali'));
      await tester.pumpAndSettle();
      expect(find.text('अञ्चल (Zone)'), findsOneWidget);
    });

    testWidgets(
        'Dialog mode searches, selects, and clears with showClearButton',
        (tester) async {
      final controller = NpAddressController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NpAddressPicker(
              controller: controller,
              addressLevel: AddressLevel.district,
              pickerMode: AddressPickerMode.dialog,
              language: AddressLanguage.english,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Select district...'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Kath');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kathmandu').last);
      await tester.pumpAndSettle();

      expect(controller.district?.id, 27);
      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(controller.district, isNull);
    });

    testWidgets('NpAddressThemeScope provides theme to descendants',
        (tester) async {
      late NpAddressTheme resolved;
      final dark = NpAddressTheme.dark();

      await tester.pumpWidget(
        MaterialApp(
          home: NpAddressThemeScope(
            theme: dark,
            child: Builder(
              builder: (context) {
                resolved = NpAddressThemeScope.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(resolved.backgroundColor, dark.backgroundColor);
      expect(resolved.dialogBackgroundColor, dark.dialogBackgroundColor);
    });
  });
}
