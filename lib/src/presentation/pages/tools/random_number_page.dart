import 'package:flutter/material.dart';
import 'dart:math';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class RandomNumberPage extends StatefulWidget {
  const RandomNumberPage({super.key});

  @override
  State<RandomNumberPage> createState() => _RandomNumberPageState();
}

class _RandomNumberPageState extends State<RandomNumberPage> {
  final TextEditingController _minController = TextEditingController(text: "1");
  final TextEditingController _maxController = TextEditingController(text: "100");
  int? _result;

  void _generate() {
    int min = int.tryParse(_minController.text) ?? 0;
    int max = int.tryParse(_maxController.text) ?? 100;
    
    if (min >= max) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الحد الأدنى يجب أن يكون أقل من الأقصى')),
      );
      return;
    }

    setState(() {
      _result = min + Random().nextInt(max - min + 1);
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد أرقام عشوائية',
        'min': 'الحد الأدنى',
        'max': 'الحد الأقصى',
        'generate': 'توليد رقم',
        'result': 'الرقم المختار:',
      },
      'en': {
        'title': 'Random Number Generator',
        'min': 'Minimum',
        'max': 'Maximum',
        'generate': 'Generate',
        'result': 'Selected Number:',
      },
      'fr': {
        'title': 'Générateur de nombres aléatoires',
        'min': 'Minimum',
        'max': 'Maximum',
        'generate': 'Générer',
        'result': 'Nombre sélectionné :',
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
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _minController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(labelText: _t('min')),
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: TextField(
                        controller: _maxController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(labelText: _t('max')),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _generate,
                child: Text(_t('generate')),
              ),
              if (_result != null) ...[
                const SizedBox(height: 60),
                Text(_t('result'), style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 32),
                  child: Text(
                    "$_result",
                    style: const TextStyle(color: AppTheme.accentGold, fontSize: 84, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
