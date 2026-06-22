import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:convert';
import '../../../config/theme.dart';

class Base64ConverterPage extends StatefulWidget {
  const Base64ConverterPage({super.key});

  @override
  State<Base64ConverterPage> createState() => _Base64ConverterPageState();
}

class _Base64ConverterPageState extends State<Base64ConverterPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  void _encode() {
    String input = _inputController.text;
    if (input.isEmpty) return;
    setState(() {
      _outputController.text = base64.encode(utf8.encode(input));
    });
  }

  void _decode() {
    String input = _inputController.text;
    if (input.isEmpty) return;
    try {
      setState(() {
        _outputController.text = utf8.decode(base64.decode(input));
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Base64 string')),
      );
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مشفر/فك تشفير Base64',
        'input': 'النص المصدر',
        'output': 'النتيجة',
        'encode': 'تشفير (Encode)',
        'decode': 'فك التشفير (Decode)',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'Base64 Encoder/Decoder',
        'input': 'Input Text',
        'output': 'Output Result',
        'encode': 'Encode',
        'decode': 'Decode',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Convertisseur Base64',
        'input': 'Texte d\'entrée',
        'output': 'Résultat',
        'encode': 'Encoder',
        'decode': 'Décoder',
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
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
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
                    child: ElevatedButton.icon(
                      onPressed: _encode,
                      icon: const Icon(Remix.lock_line, size: 18),
                      label: Text(_t('encode')),
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _decode,
                      icon: const Icon(Remix.lock_unlock_line, size: 18),
                      label: Text(_t('decode')),
                      style: OutlinedButton.styleFrom(foregroundColor: AppTheme.accentGold, side: const BorderSide(color: AppTheme.accentGold)),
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
                    maxLines: 6,
                    style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 14),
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
