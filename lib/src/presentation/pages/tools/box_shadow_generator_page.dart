import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class BoxShadowGeneratorPage extends StatefulWidget {
  const BoxShadowGeneratorPage({super.key});

  @override
  State<BoxShadowGeneratorPage> createState() => _BoxShadowGeneratorPageState();
}

class _BoxShadowGeneratorPageState extends State<BoxShadowGeneratorPage> {
  double _x = 10;
  double _y = 10;
  double _blur = 20;
  double _spread = 0;
  double _opacity = 0.5;

  String _generateCode() {
    return "box-shadow: ${_x.toInt()}px ${_y.toInt()}px ${_blur.toInt()}px ${_spread.toInt()}px rgba(0, 0, 0, $_opacity);";
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد Box Shadow',
        'x': 'الإزاحة الأفقية (X)',
        'y': 'الإزاحة العمودية (Y)',
        'blur': 'التمويه (Blur)',
        'spread': 'الانتشار (Spread)',
        'opacity': 'الشفافية',
        'copy': 'تم نسخ الكود!',
        'preview': 'المعاينة البصرية',
      },
      'en': {
        'title': 'Box Shadow Generator',
        'x': 'Horizontal Offset (X)',
        'y': 'Vertical Offset (Y)',
        'blur': 'Blur Radius',
        'spread': 'Spread Radius',
        'opacity': 'Opacity',
        'copy': 'Code Copied!',
        'preview': 'Visual Preview',
      },
      'fr': {
        'title': 'Générateur Box Shadow',
        'x': 'Décalage Horizontal (X)',
        'y': 'Décalage Vertical (Y)',
        'blur': 'Flou',
        'spread': 'Diffusion',
        'opacity': 'Opacité',
        'copy': 'Code copié !',
        'preview': 'Aperçu visuel',
      }
    };
    return translations[lang]?[key] ?? translations['en']![key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_t('title'))),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(_t('preview'), style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              Center(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: _opacity),
                        offset: Offset(_x, _y),
                        blurRadius: _blur,
                        spreadRadius: _spread,
                      )
                    ],
                  ),
                  child: const Center(child: Icon(Remix.box_3_line, color: Colors.black, size: 48)),
                ),
              ),
              const SizedBox(height: 60),
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildSlider(_t('x'), _x, -50, 50, (v) => setState(() => _x = v)),
                    _buildSlider(_t('y'), _y, -50, 50, (v) => setState(() => _y = v)),
                    _buildSlider(_t('blur'), _blur, 0, 100, (v) => setState(() => _blur = v)),
                    _buildSlider(_t('spread'), _spread, -20, 50, (v) => setState(() => _spread = v)),
                    _buildSlider(_t('opacity'), _opacity, 0, 1, (v) => setState(() => _opacity = v)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Stack(
                children: [
                  TextField(
                    controller: TextEditingController(text: _generateCode()),
                    readOnly: true,
                    style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 12),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.black.withValues(alpha: 0.2),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 0,
                    bottom: 0,
                    child: IconButton(
                      icon: const Icon(Remix.file_copy_line, color: AppTheme.accentGold, size: 20),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _generateCode()));
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, Function(double) onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            Text(value.toStringAsFixed(min >= 0 && max <= 1 ? 1 : 0), style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: AppTheme.accentGold,
          inactiveColor: Colors.white10,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
