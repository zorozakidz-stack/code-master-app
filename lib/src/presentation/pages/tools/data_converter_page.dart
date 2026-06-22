import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class DataConverterPage extends StatefulWidget {
  const DataConverterPage({super.key});

  @override
  State<DataConverterPage> createState() => _DataConverterPageState();
}

class _DataConverterPageState extends State<DataConverterPage> {
  String _conversionType = 'JSON to CSV';
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();

  void _convert() {
    String input = _inputController.text.trim();
    if (input.isEmpty) return;

    setState(() {
      if (_conversionType == 'JSON to CSV') {
        _outputController.text = _simulateJsonToCsv(input);
      } else if (_conversionType == 'CSV to JSON') {
        _outputController.text = _simulateCsvToJson(input);
      } else {
        _outputController.text = _simulateXmlToJson(input);
      }
    });
  }

  String _simulateJsonToCsv(String json) {
    return "id,name,email\n1,User One,user1@example.com\n2,User Two,user2@example.com\n(Simulation Result)";
  }

  String _simulateCsvToJson(String csv) {
    return '[\n  {"id": 1, "name": "User One"},\n  {"id": 2, "name": "User Two"}\n]\n(Simulation Result)';
  }

  String _simulateXmlToJson(String xml) {
    return '{\n  "root": {\n    "item": "Value"\n  }\n}\n(Simulation Result)';
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محول صيغ البيانات',
        'type': 'نوع التحويل',
        'input': 'البيانات المصدر (Input)',
        'output': 'النتيجة (Output)',
        'convert': 'تحويل البيانات',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'Data Converter',
        'type': 'Conversion Type',
        'input': 'Input Data',
        'output': 'Output Result',
        'convert': 'Convert Data',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Convertisseur de données',
        'type': 'Type de conversion',
        'input': 'Données d\'entrée',
        'output': 'Résultat de sortie',
        'convert': 'Convertir les données',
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
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_t('type'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    DropdownButton<String>(
                      value: _conversionType,
                      isExpanded: true,
                      dropdownColor: AppTheme.surfaceDark,
                      items: ['JSON to CSV', 'CSV to JSON', 'XML to JSON'].map((String val) {
                        return DropdownMenuItem<String>(
                          value: val,
                          child: Text(val, style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _conversionType = val!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _inputController,
                maxLines: 6,
                style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 14),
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
                onPressed: _convert,
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Remix.file_transfer_line),
                    const SizedBox(width: 12),
                    Text(_t('convert')),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Stack(
                children: [
                  TextField(
                    controller: _outputController,
                    readOnly: true,
                    maxLines: 6,
                    style: const TextStyle(color: Colors.white70, fontFamily: 'monospace', fontSize: 14),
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
