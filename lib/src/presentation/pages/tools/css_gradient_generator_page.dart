import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class CssGradientGeneratorPage extends StatefulWidget {
  const CssGradientGeneratorPage({super.key});

  @override
  State<CssGradientGeneratorPage> createState() => _CssGradientGeneratorPageState();
}

class _CssGradientGeneratorPageState extends State<CssGradientGeneratorPage> {
  Color _color1 = const Color(0xFF306998);
  Color _color2 = const Color(0xFFFFD43B);
  String _direction = 'to right';

  final List<Color> _presetColors = [
    const Color(0xFF306998), const Color(0xFFFFD43B),
    const Color(0xFF64B5F6), const Color(0xFFE91E63),
    const Color(0xFF4CAF50), const Color(0xFF00ACC1),
    const Color(0xFF9C27B0), const Color(0xFF3F51B5),
    const Color(0xFFFF9800), const Color(0xFF795548),
  ];

  String _generateCode() {
    String c1 = '#${_color1.value.toRadixString(16).substring(2).toUpperCase()}';
    String c2 = '#${_color2.value.toRadixString(16).substring(2).toUpperCase()}';
    return "background: linear-gradient($_direction, $c1, $c2);";
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد تدرجات CSS',
        'color1': 'اللون الأول',
        'color2': 'اللون الثاني',
        'direction': 'الاتجاه',
        'copy': 'تم نسخ الكود!',
        'preview': 'المعاينة البصرية',
      },
      'en': {
        'title': 'CSS Gradient Generator',
        'color1': 'First Color',
        'color2': 'Second Color',
        'direction': 'Direction',
        'copy': 'Code Copied!',
        'preview': 'Visual Preview',
      },
      'fr': {
        'title': 'Générateur de dégradés',
        'color1': 'Première couleur',
        'color2': 'Deuxième couleur',
        'direction': 'Direction',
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
              const SizedBox(height: 16),
              Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: _getBegin(),
                    end: _getEnd(),
                    colors: [_color1, _color2],
                  ),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))],
                ),
              ),
              const SizedBox(height: 40),
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildColorSelector(_t('color1'), _color1, (c) => setState(() => _color1 = c)),
                    const SizedBox(height: 24),
                    _buildColorSelector(_t('color2'), _color2, (c) => setState(() => _color2 = c)),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('direction'), style: const TextStyle(color: Colors.white54)),
                        DropdownButton<String>(
                          value: _direction,
                          dropdownColor: AppTheme.surfaceDark,
                          items: ['to right', 'to bottom', 'to left', 'to top'].map((d) {
                            return DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(color: AppTheme.accentGold)));
                          }).toList(),
                          onChanged: (v) => setState(() => _direction = v!),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Stack(
                children: [
                  TextField(
                    controller: TextEditingController(text: _generateCode()),
                    readOnly: true,
                    style: const TextStyle(color: Colors.white70, fontFamily: 'monospace', fontSize: 12),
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

  Alignment _getBegin() {
    if (_direction == 'to right') return Alignment.centerLeft;
    if (_direction == 'to left') return Alignment.centerRight;
    if (_direction == 'to bottom') return Alignment.topCenter;
    return Alignment.bottomCenter;
  }

  Alignment _getEnd() {
    if (_direction == 'to right') return Alignment.centerRight;
    if (_direction == 'to left') return Alignment.centerLeft;
    if (_direction == 'to bottom') return Alignment.bottomCenter;
    return Alignment.topCenter;
  }

  Widget _buildColorSelector(String label, Color selected, Function(Color) onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _presetColors.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final color = _presetColors[index];
              final isSelected = color == selected;
              return GestureDetector(
                onTap: () => onSelect(color),
                child: Container(
                  width: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: isSelected ? Colors.white : Colors.white24, width: isSelected ? 3 : 1),
                  ),
                  child: isSelected ? const Icon(Remix.check_line, color: Colors.white, size: 16) : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
