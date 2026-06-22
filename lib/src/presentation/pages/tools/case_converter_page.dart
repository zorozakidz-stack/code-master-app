import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';

class CaseConverterPage extends StatefulWidget {
  const CaseConverterPage({super.key});

  @override
  State<CaseConverterPage> createState() => _CaseConverterPageState();
}

class _CaseConverterPageState extends State<CaseConverterPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  void _convert(String format) {
    String text = _inputController.text.trim();
    if (text.isEmpty) return;

    List<String> words = text.split(RegExp(r'[\s_\-]+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return;

    setState(() {
      switch (format) {
        case 'camelCase':
          _outputController.text = words[0].toLowerCase() + words.skip(1).map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join();
          break;
        case 'snake_case':
          _outputController.text = words.map((w) => w.toLowerCase()).join('_');
          break;
        case 'PascalCase':
          _outputController.text = words.map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join();
          break;
        case 'kebab-case':
          _outputController.text = words.map((w) => w.toLowerCase()).join('-');
          break;
      }
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محول Case البرمجي',
        'hint': 'أدخل النص هنا...',
        'result': 'النتيجة المحولة:',
      },
      'en': {
        'title': 'Case Converter',
        'hint': 'Enter text here...',
        'result': 'Converted Result:',
      },
      'fr': {
        'title': 'Convertisseur de casse',
        'hint': 'Entrez le texte ici...',
        'result': 'Résultat converti :',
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
              TextField(
                controller: _inputController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: _t('hint'),
                  hintStyle: const TextStyle(color: Colors.white24),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildTypeBtn('camelCase'),
                  _buildTypeBtn('snake_case'),
                  _buildTypeBtn('PascalCase'),
                  _buildTypeBtn('kebab-case'),
                ],
              ),
              const SizedBox(height: 48),
              if (_outputController.text.isNotEmpty) ...[
                Text(_t('result'), style: const TextStyle(color: Colors.white54)),
                const SizedBox(height: 16),
                TextField(
                  controller: _outputController,
                  readOnly: true,
                  style: const TextStyle(color: AppTheme.accentGold, fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.2),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    suffixIcon: IconButton(
                      icon: const Icon(Remix.file_copy_line, color: Colors.white24),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _outputController.text));
                      },
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeBtn(String label) {
    return InkWell(
      onTap: () => _convert(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.2)),
        ),
        child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
