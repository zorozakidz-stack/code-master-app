import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class ColorConverterPage extends StatefulWidget {
  const ColorConverterPage({super.key});

  @override
  State<ColorConverterPage> createState() => _ColorConverterPageState();
}

class _ColorConverterPageState extends State<ColorConverterPage> {
  final TextEditingController _hexController = TextEditingController(text: "#D4AF37");
  Color _currentColor = AppTheme.accentGold;

  void _updateColor() {
    String hex = _hexController.text.trim();
    if (!hex.startsWith('#')) hex = '#$hex';
    
    try {
      if (hex.length == 7) {
        setState(() {
          _currentColor = Color(int.parse(hex.replaceFirst('#', '0xFF')));
        });
      } else if (hex.length == 9) {
        setState(() {
          _currentColor = Color(int.parse(hex.replaceFirst('#', '0x')));
        });
      }
    } catch (e) {
      // Invalid hex
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محول صيغ الألوان',
        'hex': 'رمز اللون (HEX)',
        'preview': 'معاينة اللون',
        'formats': 'الصيغ الأخرى',
      },
      'en': {
        'title': 'Color Converter',
        'hex': 'Color Hex Code',
        'preview': 'Color Preview',
        'formats': 'Other Formats',
      },
      'fr': {
        'title': 'Convertisseur de couleurs',
        'hex': 'Code Hex de couleur',
        'preview': 'Aperçu de la couleur',
        'formats': 'Autres formats',
      }
    };
    return translations[lang]?[key] ?? translations['en']![key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    HSLColor hsl = HSLColor.fromColor(_currentColor);

    return Scaffold(
      appBar: AppBar(title: Text(_t('title'))),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    TextField(
                      controller: _hexController,
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2),
                      textAlign: TextAlign.center,
                      onChanged: (val) => _updateColor(),
                      decoration: InputDecoration(
                        labelText: _t('hex'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _currentColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: _currentColor.withValues(alpha: 0.3), blurRadius: 20)],
                      ),
                      child: Center(
                        child: Text(
                          _currentColor.computeLuminance() > 0.5 ? 'Dark Text' : 'Light Text',
                          style: TextStyle(color: _currentColor.computeLuminance() > 0.5 ? Colors.black : Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(_t('formats'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildFormatCard('RGB', "rgb(${_currentColor.r.toInt()}, ${_currentColor.g.toInt()}, ${_currentColor.b.toInt()})"),
              _buildFormatCard('HSL', "hsl(${hsl.hue.toInt()}°, ${(hsl.saturation * 100).toInt()}%, ${(hsl.lightness * 100).toInt()}%)"),
              _buildFormatCard('Opacity', "${(_currentColor.a * 100).toInt()}%"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormatCard(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white54, fontWeight: FontWeight.bold)),
            Text(value, style: const TextStyle(color: Colors.white, fontFamily: 'monospace')),
          ],
        ),
      ),
    );
  }
}
