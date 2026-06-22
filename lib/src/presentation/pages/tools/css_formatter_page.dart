import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';

class CssFormatterPage extends StatefulWidget {
  const CssFormatterPage({super.key});

  @override
  State<CssFormatterPage> createState() => _CssFormatterPageState();
}

class _CssFormatterPageState extends State<CssFormatterPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  void _process(bool beautify) {
    String input = _inputController.text.trim();
    if (input.isEmpty) return;

    String result;
    if (beautify) {
      result = input
          .replaceAll(RegExp(r'\s*{\s*'), ' {\n  ')
          .replaceAll(RegExp(r'\s*;\s*'), ';\n  ')
          .replaceAll(RegExp(r'\s*}\s*'), '\n}\n\n')
          .trim();
    } else {
      result = input
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll(RegExp(r'\s*{\s*'), '{')
          .replaceAll(RegExp(r'\s*;\s*'), ';')
          .replaceAll(RegExp(r'\s*}\s*'), '}')
          .trim();
    }

    setState(() {
      _outputController.text = result;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'منسق أكواد CSS',
        'input': 'أدخل كود CSS',
        'output': 'النتيجة',
        'beautify': 'توسيع (Beautify)',
        'minify': 'ضغط (Minify)',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'CSS Formatter',
        'input': 'Enter CSS Code',
        'output': 'Result',
        'beautify': 'Beautify',
        'minify': 'Minify',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Formateur CSS',
        'input': 'Entrez le code CSS',
        'output': 'Résultat',
        'beautify': 'Embellir',
        'minify': 'Compresser',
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
              TextField(
                controller: _inputController,
                maxLines: 8,
                style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 13),
                decoration: InputDecoration(
                  labelText: _t('input'),
                  labelStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _process(true),
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                      child: Text(_t('beautify')),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _process(false),
                      style: OutlinedButton.styleFrom(foregroundColor: AppTheme.accentGold, side: const BorderSide(color: AppTheme.accentGold)),
                      child: Text(_t('minify')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Stack(
                children: [
                  TextField(
                    controller: _outputController,
                    readOnly: true,
                    maxLines: 10,
                    style: const TextStyle(color: AppTheme.successGreen, fontFamily: 'monospace', fontSize: 13),
                    decoration: InputDecoration(
                      labelText: _t('output'),
                      labelStyle: const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: Colors.black.withValues(alpha: 0.2),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton(
                      icon: const Icon(Remix.file_copy_line, color: AppTheme.accentGold, size: 20),
                      onPressed: () {
                        if (_outputController.text.isNotEmpty) {
                          Clipboard.setData(ClipboardData(text: _outputController.text));
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
                        }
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
}
