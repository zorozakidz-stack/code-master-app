import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:convert';
import '../../../config/theme.dart';

class JsonFormatterPage extends StatefulWidget {
  const JsonFormatterPage({super.key});

  @override
  State<JsonFormatterPage> createState() => _JsonFormatterPageState();
}

class _JsonFormatterPageState extends State<JsonFormatterPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  void _format() {
    String input = _inputController.text.trim();
    if (input.isEmpty) return;

    try {
      final dynamic decoded = json.decode(input);
      final String formatted = const JsonEncoder.withIndent('  ').convert(decoded);
      setState(() {
        _outputController.text = formatted;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_t('invalid')),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'منسق أكواد JSON',
        'input': 'أدخل كود JSON غير المنسق',
        'output': 'النتيجة المنسقة',
        'format': 'تنسيق الآن',
        'invalid': 'كود JSON غير صالح!',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'JSON Formatter',
        'input': 'Enter unformatted JSON',
        'output': 'Formatted Result',
        'format': 'Format Now',
        'invalid': 'Invalid JSON!',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Formateur JSON',
        'input': 'Entrez le JSON non formaté',
        'output': 'Résultat formaté',
        'format': 'Formater',
        'invalid': 'JSON invalide !',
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
                    const Icon(Remix.braces_line),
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
