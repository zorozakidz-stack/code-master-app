import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:math';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class FakeDataGeneratorPage extends StatefulWidget {
  const FakeDataGeneratorPage({super.key});

  @override
  State<FakeDataGeneratorPage> createState() => _FakeDataGeneratorPageState();
}

class _FakeDataGeneratorPageState extends State<FakeDataGeneratorPage> {
  String _selectedType = 'Name';
  double _count = 5;
  List<String> _results = [];

  final List<String> _names = ["Ahmed Ali", "Sara Smith", "John Doe", "Layla Hassan", "Jean Dupont", "Marie Curie", "Alan Turing", "Ada Lovelace"];
  final List<String> _emails = ["user1@example.com", "dev@code.ms", "test@domain.com", "admin@web.ar", "hello@world.fr"];
  final List<String> _cities = ["Riyadh", "London", "Paris", "New York", "Cairo", "Dubai", "Casablanca"];

  void _generate() {
    Random rand = Random();
    List<String> temp = [];
    for (int i = 0; i < _count.toInt(); i++) {
      if (_selectedType == 'Name') temp.add(_names[rand.nextInt(_names.length)]);
      else if (_selectedType == 'Email') temp.add(_emails[rand.nextInt(_emails.length)]);
      else temp.add(_cities[rand.nextInt(_cities.length)]);
    }
    setState(() => _results = temp);
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد بيانات وهمية',
        'type': 'نوع البيانات',
        'count': 'عدد العناصر',
        'generate': 'توليد البيانات',
        'copy': 'تم نسخ الكل!',
        'Name': 'أسماء', 'Email': 'إيميلات', 'City': 'مدن',
      },
      'en': {
        'title': 'Fake Data Generator',
        'type': 'Data Type',
        'count': 'Number of items',
        'generate': 'Generate Data',
        'copy': 'All copied!',
      },
      'fr': {
        'title': 'Générateur de données factices',
        'type': 'Type de données',
        'count': 'Nombre d\'éléments',
        'generate': 'Générer les données',
        'copy': 'Tout copié !',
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('type'), style: const TextStyle(color: Colors.white54)),
                        DropdownButton<String>(
                          value: _selectedType,
                          dropdownColor: AppTheme.surfaceDark,
                          items: ['Name', 'Email', 'City'].map((String val) {
                            return DropdownMenuItem<String>(
                              value: val,
                              child: Text(_t(val), style: const TextStyle(color: AppTheme.accentGold)),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _selectedType = val!),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('count'), style: const TextStyle(color: Colors.white54)),
                        Text("${_count.toInt()}", style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Slider(
                      value: _count,
                      min: 1,
                      max: 20,
                      activeColor: AppTheme.accentGold,
                      onChanged: (val) => setState(() => _count = val),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _generate,
                      child: Text(_t('generate')),
                    ),
                  ],
                ),
              ),
            ),
            if (_results.isNotEmpty)
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Text(_results[index], style: const TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    );
                  },
                ),
              ),
            if (_results.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _results.join('\n')));
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
                  },
                  icon: const Icon(Remix.file_copy_line),
                  label: Text(_t('copy')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
