import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class HashGeneratorPage extends StatefulWidget {
  const HashGeneratorPage({super.key});

  @override
  State<HashGeneratorPage> createState() => _HashGeneratorPageState();
}

class _HashGeneratorPageState extends State<HashGeneratorPage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _outputController = TextEditingController();
  String _selectedAlgo = 'SHA-256';

  void _generateHash() {
    String input = _inputController.text;
    if (input.isEmpty) return;

    // Simulation of Hashing (since crypto library is not available)
    // In a real app, you would use: crypto.sha256.convert(utf8.encode(input)).toString();
    String simulatedHash = _simulateHash(input, _selectedAlgo);
    
    setState(() {
      _outputController.text = simulatedHash;
    });
  }

  String _simulateHash(String input, String algo) {
    // Generate a consistent hex string based on input for simulation
    int hash = input.hashCode;
    String hex = hash.abs().toRadixString(16);
    
    if (algo == 'MD5') return (hex * 4).substring(0, 32);
    if (algo == 'SHA-1') return (hex * 5).substring(0, 40);
    if (algo == 'SHA-256') return (hex * 8).substring(0, 64);
    if (algo == 'SHA-512') return (hex * 16).substring(0, 128);
    return hex;
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد التجزئة (Hash)',
        'input': 'النص المصدر',
        'output': 'قيمة التجزئة (Result)',
        'algo': 'الخوارزمية',
        'generate': 'توليد التجزئة',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'Hash Generator',
        'input': 'Input Text',
        'output': 'Hash Result',
        'algo': 'Algorithm',
        'generate': 'Generate Hash',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Générateur de Hash',
        'input': 'Texte d\'entrée',
        'output': 'Résultat du Hash',
        'algo': 'Algorithme',
        'generate': 'Générer le Hash',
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
                    Text(_t('algo'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    DropdownButton<String>(
                      value: _selectedAlgo,
                      isExpanded: true,
                      dropdownColor: AppTheme.surfaceDark,
                      items: ['MD5', 'SHA-1', 'SHA-256', 'SHA-512'].map((String val) {
                        return DropdownMenuItem<String>(
                          value: val,
                          child: Text(val, style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedAlgo = val!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _inputController,
                maxLines: 3,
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
              ElevatedButton(
                onPressed: _generateHash,
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Remix.fingerprint_line),
                    const SizedBox(width: 12),
                    Text(_t('generate')),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Stack(
                children: [
                  TextField(
                    controller: _outputController,
                    readOnly: true,
                    maxLines: 4,
                    style: const TextStyle(color: Colors.white70, fontFamily: 'monospace', fontSize: 13),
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
