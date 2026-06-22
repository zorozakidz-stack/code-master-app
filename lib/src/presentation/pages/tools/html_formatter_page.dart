import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';

class HtmlFormatterPage extends StatefulWidget {
  const HtmlFormatterPage({super.key});

  @override
  State<HtmlFormatterPage> createState() => _HtmlFormatterPageState();
}

class _HtmlFormatterPageState extends State<HtmlFormatterPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  void _format() {
    String input = _inputController.text.trim();
    if (input.isEmpty) return;

    // Basic HTML Beautification logic
    String formatted = input
        .replaceAll(RegExp(r'>\s+<'), '>\n<')
        .replaceAll(RegExp(r'<(?!/)'), '\n<')
        .split('\n')
        .where((s) => s.trim().isNotEmpty)
        .map((s) => '  ' + s.trim())
        .join('\n');

    setState(() {
      _outputController.text = formatted.trim();
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'منسق أكواد HTML',
        'input': 'أدخل كود HTML غير المنسق',
        'output': 'النتيجة المنسقة',
        'format': 'تنسيق الآن',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'HTML Formatter',
        'input': 'Enter unformatted HTML',
        'output': 'Formatted Result',
        'format': 'Format Now',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Formateur HTML',
        'input': 'Entrez le HTML non formaté',
        'output': 'Résultat formaté',
        'format': 'Formater',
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
              ElevatedButton(
                onPressed: _format,
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Remix.html5_line),
                    const SizedBox(width: 12),
                    Text(_t('format')),
                  ],
                ),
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
