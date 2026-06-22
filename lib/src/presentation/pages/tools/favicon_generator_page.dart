import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class FaviconGeneratorPage extends StatefulWidget {
  const FaviconGeneratorPage({super.key});

  @override
  State<FaviconGeneratorPage> createState() => _FaviconGeneratorPageState();
}

class _FaviconGeneratorPageState extends State<FaviconGeneratorPage> {
  final TextEditingController _charController = TextEditingController(text: "C");
  Color _bgColor = const Color(0xFF0D1B2A);
  Color _textColor = AppTheme.accentGold;

  final List<Color> _colors = [
    const Color(0xFF0D1B2A), AppTheme.accentGold, Colors.white, Colors.red,
    Colors.blue, Colors.green, Colors.purple, Colors.orange,
  ];

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد أيقونات Favicon',
        'char': 'الحرف أو الرمز',
        'bg': 'لون الخلفية',
        'text': 'لون النص',
        'download': 'تحميل الأيقونة (محاكاة)',
        'preview': 'معاينة بمقاسات مختلفة',
      },
      'en': {
        'title': 'Favicon Generator',
        'char': 'Character or Symbol',
        'bg': 'Background Color',
        'text': 'Text Color',
        'download': 'Download (Simulated)',
        'preview': 'Preview at different sizes',
      },
      'fr': {
        'title': 'Générateur de Favicon',
        'char': 'Lettre ou symbole',
        'bg': 'Couleur de fond',
        'text': 'Couleur du texte',
        'download': 'Télécharger (Simulé)',
        'preview': 'Aperçu (différentes tailles)',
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
              GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    TextField(
                      controller: _charController,
                      maxLength: 2,
                      style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        labelText: _t('char'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 14),
                        counterText: "",
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 32),
                    _buildColorRow(_t('bg'), _bgColor, (c) => setState(() => _bgColor = c)),
                    const SizedBox(height: 24),
                    _buildColorRow(_t('text'), _textColor, (c) => setState(() => _textColor = c)),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              Text(_t('preview'), style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Wrap(
                spacing: 24,
                runSpacing: 24,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _buildFavicon(16),
                  _buildFavicon(32),
                  _buildFavicon(64),
                  _buildFavicon(128),
                ],
              ),
              const SizedBox(height: 60),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Remix.download_2_line),
                    const SizedBox(width: 12),
                    Text(_t('download')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavicon(double size) {
    return Column(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.circular(size * 0.2),
            border: Border.all(color: Colors.white10),
          ),
          child: Center(
            child: Text(
              _charController.text,
              style: TextStyle(
                color: _textColor,
                fontSize: size * 0.6,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text("${size.toInt()}px", style: const TextStyle(color: Colors.white38, fontSize: 10)),
      ],
    );
  }

  Widget _buildColorRow(String label, Color selected, Function(Color) onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 12),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _colors.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final color = _colors[index];
              final isSelected = color == selected;
              return GestureDetector(
                onTap: () => onSelect(color),
                child: Container(
                  width: 36,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: isSelected ? Colors.white : Colors.white10, width: 2),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
