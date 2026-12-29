import 'package:flutter/material.dart';

import '../enums/address_language.dart';
import '../enums/address_level.dart';
import '../enums/address_picker_mode.dart';
import '../models/models.dart';
import '../services/np_address_service.dart';
import '../theme/np_address_theme.dart';
import 'np_address_controller.dart';
import 'np_address_modal.dart';

/// Callback fired when an address value is selected with its [AddressLevel].
typedef AddressSelectionCallback = void Function(
  String value,
  AddressLevel level,
);

/// A customizable Nepal administrative address picker widget.
///
/// Supports cascading or standalone selection with dropdown, modal dialog,
/// and bottom sheet modes in English, Nepali, or bilingual display, plus
/// optional [NpAddressController] and `Form` validation via [validator].
class NpAddressPicker extends StatefulWidget {
  /// The level of administrative address dropdown(s) to display.
  final AddressLevel addressLevel;

  /// Presentation mode: [AddressPickerMode.dropdown], [AddressPickerMode.dialog],
  /// or [AddressPickerMode.bottomSheet].
  final AddressPickerMode pickerMode;

  /// Language display format: [AddressLanguage.english],
  /// [AddressLanguage.nepali], or [AddressLanguage.both].
  final AddressLanguage language;

  /// Custom theme styling for this picker widget.
  /// If `null`, inherits from [NpAddressThemeScope] or defaults to [NpAddressTheme.light].
  final NpAddressTheme? theme;

  /// Optional controller for reading, updating, and clearing selections programmatically.
  final NpAddressController? controller;

  /// Optional custom [NpAddressService]. Defaults to the cached singleton.
  final NpAddressService? service;

  /// Optional fixed width for the input fields.
  final double? width;

  /// Callback fired whenever an address value is selected.
  final AddressSelectionCallback? onSelected;

  /// Callback fired whenever any selection changes, with the full [NpAddressSelection].
  final ValueChanged<NpAddressSelection>? onSelectionChanged;

  /// Typed callback when a [Province] is selected.
  final ValueChanged<Province?>? onProvinceSelected;

  /// Typed callback when a [Zone] is selected.
  final ValueChanged<Zone?>? onZoneSelected;

  /// Typed callback when a [District] is selected.
  final ValueChanged<District?>? onDistrictSelected;

  /// Typed callback when a [Municipality] is selected.
  final ValueChanged<Municipality?>? onMunicipalitySelected;

  /// Optional [FormField] validator for the current [NpAddressSelection].
  final FormFieldValidator<NpAddressSelection>? validator;

  /// Autovalidate mode when used inside a [Form].
  final AutovalidateMode? autovalidateMode;

  /// Custom label for the Province field.
  final String? provinceLabel;

  /// Custom label for the District field.
  final String? districtLabel;

  /// Custom label for the Municipality field.
  final String? municipalityLabel;

  /// Custom placeholder for the Province field.
  final String? provincePlaceholder;

  /// Custom placeholder for the District field.
  final String? districtPlaceholder;

  /// Custom placeholder for the Municipality field.
  final String? municipalityPlaceholder;

  /// When `true`, automatically selects the first item if no initial value is provided.
  final bool autoSelectFirstItem;

  /// Whether to show a clear button when an item is selected.
  final bool showClearButton;

  /// Initial selected Province value or name.
  final String? provinceInitialValue;

  /// Initial selected District value or name.
  final String? districtInitialValue;

  /// Initial selected Municipality value or name.
  final String? municipalityInitialValue;

  /// Backward-compatible flag to show Nepali text.
  final bool useNepaliText;

  /// Optional decoration override for compatibility with Material forms.
  final InputDecoration? decoration;

  /// Padding around each field.
  final EdgeInsets? contentPadding;

  /// Optional text style.
  final TextStyle? style;

  /// Alignment for dropdown items.
  final AlignmentDirectional? alignmentDirectional;

  /// Cross-axis alignment for dropdown menu items.
  final CrossAxisAlignment? itemsCrossAxisAlignment;

  const NpAddressPicker({
    super.key,
    this.addressLevel = AddressLevel.all,
    this.pickerMode = AddressPickerMode.dropdown,
    this.language = AddressLanguage.english,
    this.theme,
    this.controller,
    this.service,
    this.width,
    this.onSelected,
    this.onSelectionChanged,
    this.onProvinceSelected,
    this.onZoneSelected,
    this.onDistrictSelected,
    this.onMunicipalitySelected,
    this.validator,
    this.autovalidateMode,
    this.provinceLabel,
    this.districtLabel,
    this.municipalityLabel,
    this.provincePlaceholder,
    this.districtPlaceholder,
    this.municipalityPlaceholder,
    this.autoSelectFirstItem = false,
    this.showClearButton = true,
    this.provinceInitialValue,
    this.districtInitialValue,
    this.municipalityInitialValue,
    this.useNepaliText = false,
    this.decoration,
    this.contentPadding,
    this.style,
    this.alignmentDirectional,
    this.itemsCrossAxisAlignment,
  });

  @override
  State<NpAddressPicker> createState() => _NpAddressPickerState();
}

class _NpAddressPickerState extends State<NpAddressPicker> {
  late NpAddressService _service;
  NpAddressController? _internalController;
  final GlobalKey<FormFieldState<NpAddressSelection>> _formFieldKey =
      GlobalKey<FormFieldState<NpAddressSelection>>();

  NpAddressController get _controller =>
      widget.controller ?? _internalController!;

  AddressLanguage get _effectiveLanguage =>
      widget.useNepaliText ? AddressLanguage.nepali : widget.language;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? NpAddressService();
    if (widget.controller == null) {
      _internalController = NpAddressController();
    }
    _controller.addListener(_handleControllerChanged);
    _applyInitialValuesIfEmpty();
  }

  @override
  void didUpdateWidget(covariant NpAddressPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.service != oldWidget.service) {
      _service = widget.service ?? NpAddressService();
    }
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      if (widget.controller == null) {
        _internalController ??= NpAddressController();
      } else {
        _internalController?.dispose();
        _internalController = null;
      }
      _controller.addListener(_handleControllerChanged);
      _formFieldKey.currentState?.didChange(_controller.selection);
    }
    if (widget.provinceInitialValue != oldWidget.provinceInitialValue ||
        widget.districtInitialValue != oldWidget.districtInitialValue ||
        widget.municipalityInitialValue != oldWidget.municipalityInitialValue) {
      _applyInitialValues();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    if (!mounted) return;
    _formFieldKey.currentState?.didChange(_controller.selection);
    setState(() {});
  }

  void _applyInitialValuesIfEmpty() {
    if (_controller.selection.isEmpty) {
      _applyInitialValues();
    }
  }

  void _applyInitialValues() {
    Province? province = _controller.province;
    District? district = _controller.district;
    Municipality? municipality = _controller.municipality;

    if (widget.provinceInitialValue != null) {
      province = _service.getProvinceByName(widget.provinceInitialValue!) ??
          _service.getProvinceByNameNp(widget.provinceInitialValue!);
    }
    if (widget.districtInitialValue != null) {
      district = _service.getDistrictByName(widget.districtInitialValue!) ??
          _service.getDistrictByNameNp(widget.districtInitialValue!);
    }
    if (widget.municipalityInitialValue != null) {
      municipality =
          _service.getMunicipalityByName(widget.municipalityInitialValue!) ??
              _service.getMunicipalityByNameNp(
                widget.municipalityInitialValue!,
              );
    }

    if (province != null || district != null || municipality != null) {
      _controller.setSelection(
        _controller.selection.copyWith(
          province: province,
          district: district,
          municipality: municipality,
        ),
      );
    }
  }

  String _provinceLabelText() =>
      widget.provinceLabel ??
      (_effectiveLanguage.includesNepali ? 'प्रदेश (Province)' : 'Province');

  String _districtLabelText() =>
      widget.districtLabel ??
      (_effectiveLanguage.includesNepali ? 'जिल्ला (District)' : 'District');

  String _municipalityLabelText() =>
      widget.municipalityLabel ??
      (_effectiveLanguage.includesNepali
          ? 'स्थानीय तह (Local Level)'
          : 'Local Level');

  String _provincePlaceholderText() =>
      widget.provincePlaceholder ??
      (_effectiveLanguage.includesNepali
          ? 'प्रदेश छान्नुहोस्'
          : 'Select province...');

  String _districtPlaceholderText() =>
      widget.districtPlaceholder ??
      (_effectiveLanguage.includesNepali
          ? 'जिल्ला छान्नुहोस्'
          : 'Select district...');

  String _municipalityPlaceholderText() =>
      widget.municipalityPlaceholder ??
      (_effectiveLanguage.includesNepali
          ? 'स्थानीय तह छान्नुहोस्'
          : 'Select local level...');

  void _notifySelectionChanged() {
    final selection = _controller.selection;
    _formFieldKey.currentState?.didChange(selection);
    widget.onSelectionChanged?.call(selection);
  }

  Widget _buildField<T>({
    required List<T> items,
    required String label,
    required String placeholder,
    required T? selectedItem,
    required AddressLevel level,
    required ValueChanged<T?> onChanged,
    required NpAddressTheme theme,
    bool hasError = false,
  }) {
    final hasSelection = selectedItem != null;
    final selectedText = hasSelection
        ? _service.getDisplayName(selectedItem, _effectiveLanguage)
        : '';
    final errorColor = Theme.of(context).colorScheme.error;
    final borderColor = hasError
        ? errorColor
        : (hasSelection ? theme.focusedBorderColor : theme.borderColor);

    // If modal dialog or bottom sheet
    if (widget.pickerMode == AddressPickerMode.dialog ||
        widget.pickerMode == AddressPickerMode.bottomSheet) {
      return Padding(
        padding: widget.contentPadding ??
            EdgeInsets.only(bottom: theme.fieldSpacing),
        child: SizedBox(
          width: widget.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: theme.labelStyle),
              SizedBox(height: theme.labelSpacing),
              InkWell(
                borderRadius: theme.borderRadius,
                onTap: () async {
                  final T? result =
                      widget.pickerMode == AddressPickerMode.dialog
                          ? await showNpAddressDialog<T>(
                              context: context,
                              title: label,
                              items: items,
                              selectedItem: selectedItem,
                              language: _effectiveLanguage,
                              theme: theme,
                            )
                          : await showNpAddressBottomSheet<T>(
                              context: context,
                              title: label,
                              items: items,
                              selectedItem: selectedItem,
                              language: _effectiveLanguage,
                              theme: theme,
                            );

                  if (result != null) {
                    onChanged(result);
                    final displayName =
                        _service.getDisplayName(result, _effectiveLanguage);
                    widget.onSelected?.call(displayName, level);
                  }
                },
                child: Container(
                  padding: theme.padding,
                  decoration: BoxDecoration(
                    color: theme.backgroundColor,
                    borderRadius: theme.borderRadius,
                    border: Border.all(
                      color: borderColor,
                      width: theme.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          hasSelection ? selectedText : placeholder,
                          style: hasSelection
                              ? theme.textStyle
                              : theme.placeholderStyle,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasSelection && widget.showClearButton)
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => onChanged(null),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              Icons.close,
                              size: 16,
                              color: theme.iconColor,
                            ),
                          ),
                        ),
                      Icon(
                        Icons.unfold_more_rounded,
                        size: 18,
                        color: theme.iconColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Dropdown selector
    final stringItems = items
        .map((e) => _service.getDisplayName(e, _effectiveLanguage))
        .toList();

    String? currentVal;
    if (selectedItem != null) {
      currentVal = _service.getDisplayName(selectedItem, _effectiveLanguage);
    } else if (widget.autoSelectFirstItem && stringItems.isNotEmpty) {
      currentVal = stringItems.first;
    }

    return Padding(
      padding:
          widget.contentPadding ?? EdgeInsets.only(bottom: theme.fieldSpacing),
      child: SizedBox(
        width: widget.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: theme.labelStyle),
            SizedBox(height: theme.labelSpacing),
            Container(
              decoration: BoxDecoration(
                color: theme.backgroundColor,
                borderRadius: theme.borderRadius,
                border: Border.all(
                  color: borderColor,
                  width: theme.borderWidth,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String?>(
                  value: stringItems.contains(currentVal) ? currentVal : null,
                  hint: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      placeholder,
                      style: theme.placeholderStyle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  isExpanded: true,
                  icon: Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Icon(
                      Icons.unfold_more_rounded,
                      size: 18,
                      color: theme.iconColor,
                    ),
                  ),
                  dropdownColor: theme.dialogBackgroundColor,
                  borderRadius: theme.borderRadius,
                  style: theme.textStyle,
                  items: stringItems.map((title) {
                    final isItemActive = title == currentVal;
                    return DropdownMenuItem<String?>(
                      value: title,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          title,
                          style: theme.itemTextStyle.copyWith(
                            fontWeight: isItemActive
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isItemActive
                                ? theme.itemSelectedTextColor
                                : null,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue == null) {
                      onChanged(null);
                      return;
                    }
                    final item = items.firstWhere(
                      (e) =>
                          _service.getDisplayName(e, _effectiveLanguage) ==
                          newValue,
                    );
                    onChanged(item);
                    widget.onSelected?.call(newValue, level);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerBody(
    BuildContext context,
    NpAddressTheme theme, {
    required bool hasError,
  }) {
    switch (widget.addressLevel) {
      case AddressLevel.province:
        return _buildField<Province>(
          items: _service.provinces,
          label: _provinceLabelText(),
          placeholder: _provincePlaceholderText(),
          selectedItem: _controller.province,
          level: AddressLevel.province,
          theme: theme,
          hasError: hasError,
          onChanged: (p) {
            _controller.setProvince(p, cascadeClear: false);
            widget.onProvinceSelected?.call(p);
            _notifySelectionChanged();
          },
        );

      case AddressLevel.zone:
        return _buildField<Zone>(
          items: _service.zones,
          label: _effectiveLanguage.includesNepali ? 'अञ्चल (Zone)' : 'Zone',
          placeholder: _effectiveLanguage.includesNepali
              ? 'अञ्चल छान्नुहोस्'
              : 'Select zone...',
          selectedItem: _controller.zone,
          level: AddressLevel.zone,
          theme: theme,
          hasError: hasError,
          onChanged: (z) {
            _controller.setZone(z);
            widget.onZoneSelected?.call(z);
            _notifySelectionChanged();
          },
        );

      case AddressLevel.district:
        return _buildField<District>(
          items: _service.districts,
          label: _districtLabelText(),
          placeholder: _districtPlaceholderText(),
          selectedItem: _controller.district,
          level: AddressLevel.district,
          theme: theme,
          hasError: hasError,
          onChanged: (d) {
            _controller.setDistrict(d, cascadeClear: false);
            widget.onDistrictSelected?.call(d);
            _notifySelectionChanged();
          },
        );

      case AddressLevel.municipality:
        return _buildField<Municipality>(
          items: _service.municipalities,
          label: _municipalityLabelText(),
          placeholder: _municipalityPlaceholderText(),
          selectedItem: _controller.municipality,
          level: AddressLevel.municipality,
          theme: theme,
          hasError: hasError,
          onChanged: (m) {
            _controller.setMunicipality(m);
            widget.onMunicipalitySelected?.call(m);
            _notifySelectionChanged();
          },
        );

      case AddressLevel.ward:
        return const SizedBox.shrink();

      case AddressLevel.all:
        final selectedProvince = _controller.province;
        final selectedDistrict = _controller.district;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. Province Selector
            _buildField<Province>(
              items: _service.provinces,
              label: _provinceLabelText(),
              placeholder: _provincePlaceholderText(),
              selectedItem: selectedProvince,
              level: AddressLevel.province,
              theme: theme,
              hasError: hasError && selectedProvince == null,
              onChanged: (p) {
                _controller.setProvince(p);
                widget.onProvinceSelected?.call(p);
                widget.onDistrictSelected?.call(null);
                widget.onMunicipalitySelected?.call(null);
                _notifySelectionChanged();
              },
            ),

            // 2. District Selector (filtered by selected province)
            _buildField<District>(
              items: selectedProvince != null
                  ? _service.getDistrictsByProvince(selectedProvince.id)
                  : _service.districts,
              label: _districtLabelText(),
              placeholder: _districtPlaceholderText(),
              selectedItem: selectedDistrict,
              level: AddressLevel.district,
              theme: theme,
              hasError: hasError && selectedDistrict == null,
              onChanged: (d) {
                _controller.setDistrict(d);
                widget.onDistrictSelected?.call(d);
                widget.onMunicipalitySelected?.call(null);
                _notifySelectionChanged();
              },
            ),

            // 3. Municipality Selector (filtered by selected district)
            _buildField<Municipality>(
              items: selectedDistrict != null
                  ? _service.getMunicipalitiesByDistrict(selectedDistrict.id)
                  : _service.municipalities,
              label: _municipalityLabelText(),
              placeholder: _municipalityPlaceholderText(),
              selectedItem: _controller.municipality,
              level: AddressLevel.municipality,
              theme: theme,
              hasError: hasError && _controller.municipality == null,
              onChanged: (m) {
                _controller.setMunicipality(m);
                widget.onMunicipalitySelected?.call(m);
                _notifySelectionChanged();
              },
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme ?? NpAddressThemeScope.of(context);

    return FormField<NpAddressSelection>(
      key: _formFieldKey,
      initialValue: _controller.selection,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (fieldState) {
        final body = _buildPickerBody(
          context,
          theme,
          hasError: fieldState.hasError,
        );
        if (!fieldState.hasError) return body;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            body,
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                fieldState.errorText!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
