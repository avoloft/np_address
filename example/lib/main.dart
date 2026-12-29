import 'package:flutter/material.dart';
import 'package:np_address/np_address.dart';

void main() => runApp(const NpAddressApp());

class NpAddressApp extends StatefulWidget {
  const NpAddressApp({super.key});

  @override
  State<NpAddressApp> createState() => _NpAddressAppState();
}

class _NpAddressAppState extends State<NpAddressApp> {
  bool _isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nepal Address Picker',
      debugShowCheckedModeBanner: false,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        fontFamilyFallback: const ['NotoSansDevanagari'],
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF0F172A),
          surface: Color(0xFFFFFFFF),
          onSurface: Color(0xFF0F172A),
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        fontFamilyFallback: const ['NotoSansDevanagari'],
        scaffoldBackgroundColor: const Color(0xFF09090B),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFAFAFA),
          surface: Color(0xFF18181B),
          onSurface: Color(0xFFFAFAFA),
        ),
      ),
      home: AddressDemoScreen(
        isDark: _isDark,
        onToggleTheme: () => setState(() => _isDark = !_isDark),
      ),
    );
  }
}

class AddressDemoScreen extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const AddressDemoScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<AddressDemoScreen> createState() => _AddressDemoScreenState();
}

class _AddressDemoScreenState extends State<AddressDemoScreen> {
  final _service = NpAddressService();
  final _formKey = GlobalKey<FormState>();
  final _controller = NpAddressController();

  AddressLanguage _language = AddressLanguage.both;
  AddressPickerMode _pickerMode = AddressPickerMode.dropdown;
  double _borderRadius = 8.0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onSelectionChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onSelectionChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onSelectionChanged() {
    if (mounted) setState(() {});
  }

  NpAddressTheme get _activeTheme {
    final base =
        widget.isDark ? NpAddressTheme.dark() : NpAddressTheme.light();
    const fallback = ['NotoSansDevanagari'];
    return base.copyWith(
      borderWidth: 0,
      backgroundColor:
          widget.isDark ? const Color(0xFF27272A) : const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(_borderRadius),
      textStyle: base.textStyle.copyWith(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
      ),
      placeholderStyle: base.placeholderStyle.copyWith(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
      ),
      labelStyle: base.labelStyle.copyWith(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
      ),
      itemTextStyle: base.itemTextStyle.copyWith(
        fontFamily: 'Roboto',
        fontFamilyFallback: fallback,
      ),
    );
  }

  String _formatSelectionSummary(NpAddressSelection selection) {
    final parts = <String>[
      if (selection.municipality != null)
        selection.municipality!.displayName(_language),
      if (selection.district != null)
        selection.district!.displayName(_language),
      if (selection.province != null)
        selection.province!.displayName(_language),
    ];
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final cardBg = isDark ? const Color(0xFF18181B) : Colors.white;
    final textPrimary =
        isDark ? const Color(0xFFFAFAFA) : const Color(0xFF0F172A);
    final textSecondary =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF64748B);
    final selection = _controller.selection;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: cardBg,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF27272A)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('🇳🇵', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'np_address',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
                  ),
                  Text(
                    '7 Provinces • 77 Districts • 753 Local Levels',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              size: 20,
              color: textSecondary,
            ),
            onPressed: widget.onToggleTheme,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          // Configuration Card
          _buildCard(
            cardBg: cardBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Configuration',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'LANGUAGE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                _buildPillBar<AddressLanguage>(
                  isDark: isDark,
                  options: const [
                    _PillOption(AddressLanguage.english, 'English'),
                    _PillOption(AddressLanguage.nepali, 'नेपाली'),
                    _PillOption(AddressLanguage.both, 'Both'),
                  ],
                  selected: _language,
                  onSelected: (val) => setState(() => _language = val),
                ),
                const SizedBox(height: 12),
                Text(
                  'DISPLAY MODE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                _buildPillBar<AddressPickerMode>(
                  isDark: isDark,
                  options: const [
                    _PillOption(AddressPickerMode.dropdown, 'Dropdown'),
                    _PillOption(AddressPickerMode.dialog, 'Dialog'),
                    _PillOption(AddressPickerMode.bottomSheet, 'Sheet'),
                  ],
                  selected: _pickerMode,
                  onSelected: (val) => setState(() => _pickerMode = val),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CORNER RADIUS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      '${_borderRadius.toInt()} px',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderThemeData(
                    thumbColor: isDark ? Colors.white : const Color(0xFF0F172A),
                    activeTrackColor:
                        isDark ? Colors.white : const Color(0xFF0F172A),
                    inactiveTrackColor: isDark
                        ? const Color(0xFF27272A)
                        : const Color(0xFFE2E8F0),
                    trackHeight: 2,
                  ),
                  child: Slider(
                    value: _borderRadius,
                    min: 0,
                    max: 20,
                    divisions: 10,
                    onChanged: (v) => setState(() => _borderRadius = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Cascading Picker Card
          _buildCard(
            cardBg: cardBg,
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cascading Address Selector',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Province • District • Local Level',
                              style: TextStyle(
                                fontSize: 12,
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!selection.isEmpty)
                        TextButton.icon(
                          onPressed: () {
                            _controller.clear();
                            _formKey.currentState?.reset();
                          },
                          icon: Icon(Icons.refresh_rounded,
                              size: 16, color: textSecondary),
                          label: Text(
                            'Reset',
                            style: TextStyle(
                              fontSize: 12,
                              color: textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  NpAddressPicker(
                    controller: _controller,
                    language: _language,
                    pickerMode: _pickerMode,
                    theme: _activeTheme,
                    validator: (value) => value == null || !value.isComplete
                        ? 'Please select province, district, and local level.'
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: _buildButton(
                          isDark: isDark,
                          icon: Icons.check_circle_outline_rounded,
                          label: 'Validate Address',
                          onTap: () {
                            if (_formKey.currentState!.validate()) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Verified: ${_formatSelectionSummary(_controller.selection)}',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  if (!selection.isEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF27272A)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: textPrimary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _formatSelectionSummary(selection),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Modal Pickers Card
          _buildCard(
            cardBg: cardBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Standalone Searchable Modals',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Open searchable dialogs and bottom sheets from anywhere.',
                  style: TextStyle(fontSize: 12, color: textSecondary),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildButton(
                      isDark: isDark,
                      icon: Icons.search,
                      label: 'District Dialog',
                      onTap: () async {
                        final district = await showNpAddressDialog<District>(
                          context: context,
                          title: 'Select District (जिल्ला)',
                          items: _service.districts,
                          selectedItem: _controller.district,
                          language: _language,
                          theme: _activeTheme,
                        );
                        if (district != null) {
                          final province =
                              _service.getProvinceForDistrict(district);
                          _controller.setSelection(
                            NpAddressSelection(
                              province: province,
                              district: district,
                            ),
                          );
                        }
                      },
                    ),
                    _buildButton(
                      isDark: isDark,
                      icon: Icons.layers_outlined,
                      label: 'Municipality Sheet',
                      onTap: () async {
                        final municipality =
                            await showNpAddressBottomSheet<Municipality>(
                          context: context,
                          title: 'Select Local Level (स्थानीय तह)',
                          items: _service.municipalities,
                          selectedItem: _controller.municipality,
                          language: _language,
                          theme: _activeTheme,
                        );
                        if (municipality != null) {
                          final district = _service
                              .getDistrictForMunicipality(municipality);
                          final province = district != null
                              ? _service.getProvinceForDistrict(district)
                              : null;
                          _controller.setSelection(
                            NpAddressSelection(
                              province: province,
                              district: district,
                              municipality: municipality,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCard({
    required Color cardBg,
    required Widget child,
  }) {
    final isDark = widget.isDark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
  }

  Widget _buildPillBar<T>({
    required bool isDark,
    required List<_PillOption<T>> options,
    required T selected,
    required ValueChanged<T> onSelected,
  }) {
    final barBg = isDark ? const Color(0xFF09090B) : const Color(0xFFF1F5F9);
    final activeBg = isDark ? const Color(0xFF27272A) : Colors.white;
    final activeText = isDark ? Colors.white : const Color(0xFF0F172A);
    final inactiveText =
        isDark ? const Color(0xFFA1A1AA) : const Color(0xFF64748B);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: barBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.value == selected;
          return Expanded(
            child: InkWell(
              onTap: () => onSelected(opt.value),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? activeBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  opt.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? activeText : inactiveText,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildButton({
    required bool isDark,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final btnBg = isDark ? const Color(0xFFFAFAFA) : const Color(0xFF0F172A);
    final btnText = isDark ? const Color(0xFF09090B) : Colors.white;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: btnBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: btnText),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: btnText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillOption<T> {
  final T value;
  final String label;

  const _PillOption(this.value, this.label);
}
