import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class BorderRadiusGeneratorPage extends StatefulWidget {
  const BorderRadiusGeneratorPage({super.key});

  @override
  State<BorderRadiusGeneratorPage> createState() => _BorderRadiusGeneratorPageState();
}

class _BorderRadiusGeneratorPageState extends State<BorderRadiusGeneratorPage> {
  double _all = 20;
  double _tl = 20;
  double _tr = 20;
  double _bl = 20;
  double _br = 20;
  bool _unified = true;

  String _generateCode() {
    if (_unified) {
      return "border-radius: ${_all.toInt()}px;";
    } else {
      return "border-radius: ${_tl.toInt()}px ${_tr.toInt()}px ${_br.toInt()}px ${_bl.toInt()}px;";
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد Border Radius',
        'unified': 'توحيد جميع الزوايا',
        'all': 'جميع الزوايا',
        'tl': 'أعلى يسار',
        'tr': 'أعلى يمين',
        'bl': 'أسفل يسار',
        'br': 'أسفل يمين',
        'copy': 'تم نسخ الكود!',
        'preview': 'المعاينة البصرية',
      },
      'en': {
        'title': 'Border Radius Generator',
        'unified': 'Unify All Corners',
        'all': 'All Corners',
        'tl': 'Top Left',
        'tr': 'Top Right',
        'bl': 'Bottom Left',
        'br': 'Bottom Right',
        'copy': 'Code Copied!',
        'preview': 'Visual Preview',
      },
      'fr': {
        'title': 'Générateur Border Radius',
        'unified': 'Unifier les coins',
        'all': 'Tous les coins',
        'tl': 'Haut Gauche',
        'tr': 'Haut Droite',
        'bl': 'Bas Gauche',
        'br': 'Bas Droite',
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
                    borderRadius: _unified 
                        ? BorderRadius.circular(_all) 
                        : BorderRadius.only(
                            topLeft: Radius.circular(_tl),
                            topRight: Radius.circular(_tr),
                            bottomLeft: Radius.circular(_bl),
                            bottomRight: Radius.circular(_br),
                          ),
                  ),
                  child: const Center(child: Icon(Remix.square_line, color: Colors.black, size: 48)),
                ),
              ),
              const SizedBox(height: 60),
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('unified'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Switch(
                          value: _unified,
                          activeColor: AppTheme.accentGold,
                          onChanged: (val) => setState(() => _unified = val),
                        ),
                      ],
                    ),
                    const Divider(color: Colors.white10, height: 32),
                    if (_unified)
                      _buildSlider(_t('all'), _all, (v) => setState(() => _all = v))
                    else ...[
                      _buildSlider(_t('tl'), _tl, (v) => setState(() => _tl = v)),
                      _buildSlider(_t('tr'), _tr, (v) => setState(() => _tr = v)),
                      _buildSlider(_t('bl'), _bl, (v) => setState(() => _bl = v)),
                      _buildSlider(_t('br'), _br, (v) => setState(() => _br = v)),
                    ],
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

  Widget _buildSlider(String label, double value, Function(double) onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            Text("${value.toInt()}px", style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: value,
          min: 0,
          max: 100,
          activeColor: AppTheme.accentGold,
          inactiveColor: Colors.white10,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
