import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class RobotsGeneratorPage extends StatefulWidget {
  const RobotsGeneratorPage({super.key});

  @override
  State<RobotsGeneratorPage> createState() => _RobotsGeneratorPageState();
}

class _RobotsGeneratorPageState extends State<RobotsGeneratorPage> {
  bool _allowAll = true;
  final TextEditingController _disallowController = TextEditingController(text: "/admin\n/private\n/tmp");
  String _result = "";

  void _generate() {
    String output = "User-agent: *\n";
    if (_allowAll) {
      output += "Allow: /\n";
    } else {
      output += "Disallow: /\n";
    }

    final paths = _disallowController.text.split('\n').where((s) => s.trim().isNotEmpty);
    for (var path in paths) {
      output += "Disallow: ${path.trim()}\n";
    }
    
    output += "\nSitemap: https://example.com/sitemap.xml";

    setState(() {
      _result = output;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد ملفات robots.txt',
        'allow': 'السماح لجميع الروبوتات',
        'paths': 'المسارات الممنوعة (Disallow)',
        'hint': 'أدخل مساراً في كل سطر...',
        'generate': 'توليد الملف',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'robots.txt Generator',
        'allow': 'Allow All Robots',
        'paths': 'Disallowed Paths',
        'hint': 'One path per line...',
        'generate': 'Generate File',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Générateur robots.txt',
        'allow': 'Autoriser tous les robots',
        'paths': 'Chemins interdits',
        'hint': 'Un chemin par ligne...',
        'generate': 'Générer le fichier',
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
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_t('allow'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        Switch(
                          value: _allowAll,
                          activeColor: AppTheme.accentGold,
                          onChanged: (val) => setState(() => _allowAll = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _disallowController,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
                      decoration: InputDecoration(
                        labelText: _t('paths'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                        hintText: _t('hint'),
                        hintStyle: const TextStyle(color: Colors.white24),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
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
              if (_result.isNotEmpty) ...[
                const SizedBox(height: 48),
                Stack(
                  children: [
                    TextField(
                      controller: TextEditingController(text: _result),
                      readOnly: true,
                      maxLines: 8,
                      style: const TextStyle(color: AppTheme.successGreen, fontFamily: 'monospace', fontSize: 13),
                      decoration: InputDecoration(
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
                          Clipboard.setData(ClipboardData(text: _result));
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
