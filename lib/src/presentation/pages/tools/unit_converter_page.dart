import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class UnitConverterPage extends StatefulWidget {
  const UnitConverterPage({super.key});

  @override
  State<UnitConverterPage> createState() => _UnitConverterPageState();
}

class _UnitConverterPageState extends State<UnitConverterPage> {
  String _selectedCategory = 'Length';
  String _fromUnit = 'Meter';
  String _toUnit = 'Kilometer';
  final TextEditingController _valueController = TextEditingController();
  double _result = 0.0;

  final Map<String, List<String>> _units = {
    'Length': ['Meter', 'Kilometer', 'Mile', 'Foot', 'Inch', 'Centimeter'],
    'Weight': ['Gram', 'Kilogram', 'Pound', 'Ounce', 'Ton'],
    'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin'],
    'Volume': ['Liter', 'Milliliter', 'Gallon', 'Cup'],
    'Speed': ['KM/H', 'MPH', 'Meter/Sec'],
    'Pressure': ['Pascal', 'Bar', 'PSI', 'Atmosphere'],
  };

  void _convert() {
    double value = double.tryParse(_valueController.text) ?? 0.0;
    setState(() {
      _result = _performConversion(_selectedCategory, _fromUnit, _toUnit, value);
    });
  }

  double _performConversion(String category, String from, String to, double value) {
    if (from == to) return value;

    if (category == 'Length') {
      // Base unit: Meter
      double base;
      switch (from) {
        case 'Meter': base = value; break;
        case 'Kilometer': base = value * 1000; break;
        case 'Mile': base = value * 1609.34; break;
        case 'Foot': base = value * 0.3048; break;
        case 'Inch': base = value * 0.0254; break;
        case 'Centimeter': base = value * 0.01; break;
        default: base = value;
      }
      switch (to) {
        case 'Meter': return base;
        case 'Kilometer': return base / 1000;
        case 'Mile': return base / 1609.34;
        case 'Foot': return base / 0.3048;
        case 'Inch': return base / 0.0254;
        case 'Centimeter': return base / 0.01;
      }
    } else if (category == 'Weight') {
      // Base: Gram
      double base;
      switch (from) {
        case 'Gram': base = value; break;
        case 'Kilogram': base = value * 1000; break;
        case 'Pound': base = value * 453.592; break;
        case 'Ounce': base = value * 28.3495; break;
        case 'Ton': base = value * 1000000; break;
        default: base = value;
      }
      switch (to) {
        case 'Gram': return base;
        case 'Kilogram': return base / 1000;
        case 'Pound': return base / 453.592;
        case 'Ounce': return base / 28.3495;
        case 'Ton': return base / 1000000;
      }
    } else if (category == 'Temperature') {
      if (from == 'Celsius' && to == 'Fahrenheit') return (value * 9 / 5) + 32;
      if (from == 'Celsius' && to == 'Kelvin') return value + 273.15;
      if (from == 'Fahrenheit' && to == 'Celsius') return (value - 32) * 5 / 9;
      if (from == 'Fahrenheit' && to == 'Kelvin') return (value - 32) * 5 / 9 + 273.15;
      if (from == 'Kelvin' && to == 'Celsius') return value - 273.15;
      if (from == 'Kelvin' && to == 'Fahrenheit') return (value - 273.15) * 9 / 5 + 32;
    }
    // Add other categories...
    return value;
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محول الوحدات',
        'category': 'الفئة',
        'from': 'من',
        'to': 'إلى',
        'value': 'القيمة',
        'convert': 'تحويل',
        'result': 'النتيجة',
        'Length': 'الطول', 'Weight': 'الوزن', 'Temperature': 'الحرارة',
        'Volume': 'الحجم', 'Speed': 'السرعة', 'Pressure': 'الضغط',
      },
      'en': {
        'title': 'Unit Converter',
        'category': 'Category',
        'from': 'From',
        'to': 'To',
        'value': 'Value',
        'convert': 'Convert',
        'result': 'Result',
      },
      'fr': {
        'title': 'Convertisseur d\'unités',
        'category': 'Catégorie',
        'from': 'De',
        'to': 'À',
        'value': 'Valeur',
        'convert': 'Convertir',
        'result': 'Résultat',
      }
    };
    return translations[lang]?[key] ?? translations['en']![key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('title')),
        leading: IconButton(
          icon: const Icon(Remix.arrow_left_s_line),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Remix.arrow_left_right_line, color: AppTheme.accentGold),
                        const SizedBox(width: 12),
                        Text(_t('category'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildDropdown(_selectedCategory, _units.keys.toList(), (val) {
                      setState(() {
                        _selectedCategory = val!;
                        _fromUnit = _units[_selectedCategory]![0];
                        _toUnit = _units[_selectedCategory]![1];
                      });
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextField(
                      controller: _valueController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: _t('value'),
                        labelStyle: const TextStyle(color: Colors.white54),
                        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.accentGold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_t('from'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              _buildDropdown(_fromUnit, _units[_selectedCategory]!, (val) => setState(() => _fromUnit = val!)),
                            ],
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Icon(Remix.arrow_right_line, color: AppTheme.accentGold),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_t('to'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                              _buildDropdown(_toUnit, _units[_selectedCategory]!, (val) => setState(() => _toUnit = val!)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _convert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 56),
                ),
                child: Text(_t('convert'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ),
              const SizedBox(height: 40),
              if (_result != 0)
                GlassCard(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Text(_t('result'), style: const TextStyle(color: Colors.white54)),
                      const SizedBox(height: 12),
                      Text(
                        _result.toStringAsFixed(4).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), ''),
                        style: const TextStyle(color: AppTheme.accentGold, fontSize: 36, fontWeight: FontWeight.bold),
                      ),
                      Text(_fromUnit == _toUnit ? '' : _toUnit, style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(String value, List<String> items, Function(String?) onChanged) {
    return DropdownButton<String>(
      value: value,
      isExpanded: true,
      dropdownColor: AppTheme.surfaceDark,
      underline: Container(height: 1, color: Colors.white10),
      items: items.map((String val) {
        return DropdownMenuItem<String>(
          value: val,
          child: Text(val, style: const TextStyle(color: Colors.white, fontSize: 14)),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }
}
