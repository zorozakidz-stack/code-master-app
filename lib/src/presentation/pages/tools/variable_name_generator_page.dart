import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class VariableNameGeneratorPage extends StatefulWidget {
  const VariableNameGeneratorPage({super.key});

  @override
  State<VariableNameGeneratorPage> createState() => _VariableNameGeneratorPageState();
}

class _VariableNameGeneratorPageState extends State<VariableNameGeneratorPage> {
  final TextEditingController _inputController = TextEditingController();
  String _selectedFormat = 'camelCase';
  String _result = "";
  List<String> _suggestions = [];

  void _generate() {
    String text = _inputController.text.trim();
    if (text.isEmpty) return;

    List<String> words = text.split(RegExp(r'[\s_\-]+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return;

    setState(() {
      _result = _applyFormat(words, _selectedFormat);
      _suggestions = [
        _applyFormat(words, 'camelCase'),
        _applyFormat(words, 'snake_case'),
        _applyFormat(words, 'PascalCase'),
        _applyFormat(words, 'kebab-case'),
      ];
    });
  }

  String _applyFormat(List<String> words, String format) {
    switch (format) {
      case 'camelCase':
        return words[0].toLowerCase() + words.skip(1).map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join();
      case 'snake_case':
        return words.map((w) => w.toLowerCase()).join('_');
      case 'PascalCase':
        return words.map((w) => w[0].toUpperCase() + w.substring(1).toLowerCase()).join();
      case 'kebab-case':
        return words.map((w) => w.toLowerCase()).join('-');
      default:
        return words.join();
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد أسماء المتغيرات',
        'hint': 'أدخل فكرة المتغير (مثلاً: user profile photo)',
        'format': 'نمط التسمية',
        'generate': 'توليد الاسم',
        'suggestions': 'اقتراحات إضافية:',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'Variable Name Generator',
        'hint': 'Enter variable concept (e.g., user profile photo)',
        'format': 'Naming Convention',
        'generate': 'Generate Name',
        'suggestions': 'Additional Suggestions:',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Générateur de noms',
        'hint': 'Entrez le concept (ex: photo profil)',
        'format': 'Convention de nommage',
        'generate': 'Générer le nom',
        'suggestions': 'Suggestions additionnelles :',
        'copy': 'Copié !',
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
                      controller: _inputController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: _t('hint'),
                        hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                        prefixIcon: const Icon(Remix.edit_box_line, color: AppTheme.accentGold),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('format'), style: const TextStyle(color: Colors.white54)),
                        DropdownButton<String>(
                          value: _selectedFormat,
                          dropdownColor: AppTheme.surfaceDark,
                          items: ['camelCase', 'snake_case', 'PascalCase', 'kebab-case'].map((String val) {
                            return DropdownMenuItem<String>(
                              value: val,
                              child: Text(val, style: const TextStyle(color: AppTheme.accentGold)),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedFormat = val!),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _generate,
                child: Text(_t('generate')),
              ),
              if (_result.isNotEmpty) ...[
                const SizedBox(height: 48),
                TextField(
                  controller: TextEditingController(text: _result),
                  readOnly: true,
                  style: const TextStyle(color: AppTheme.accentGold, fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                  textAlign: TextAlign.center,
                  decoration: InputDecoration(
                    suffixIcon: IconButton(
                      icon: const Icon(Remix.file_copy_line, color: Colors.white24),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _result));
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    const Icon(Remix.lightbulb_line, color: AppTheme.accentGold, size: 18),
                    const SizedBox(width: 8),
                    Text(_t('suggestions'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _suggestions.map((s) => _buildSuggestionChip(s)).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text) {
    return InkWell(
      onTap: () {
        Clipboard.setData(ClipboardData(text: text));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, fontFamily: 'monospace')),
      ),
    );
  }
}
