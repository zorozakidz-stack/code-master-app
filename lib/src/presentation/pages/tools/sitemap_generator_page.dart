import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class SitemapGeneratorPage extends StatefulWidget {
  const SitemapGeneratorPage({super.key});

  @override
  State<SitemapGeneratorPage> createState() => _SitemapGeneratorPageState();
}

class _SitemapGeneratorPageState extends State<SitemapGeneratorPage> {
  final TextEditingController _urlsController = TextEditingController(text: "https://example.com/\nhttps://example.com/about\nhttps://example.com/contact");
  String _frequency = 'weekly';
  String _result = "";

  void _generate() {
    String output = '<?xml version="1.0" encoding="UTF-8"?>\n';
    output += '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n';

    final urls = _urlsController.text.split('\n').where((s) => s.trim().isNotEmpty);
    final date = DateTime.now().toIso8601String().substring(0, 10);

    for (var url in urls) {
      output += '  <url>\n';
      output += '    <loc>${url.trim()}</loc>\n';
      output += '    <lastmod>$date</lastmod>\n';
      output += '    <changefreq>$_frequency</changefreq>\n';
      output += '    <priority>0.8</priority>\n';
      output += '  </url>\n';
    }
    
    output += '</urlset>';

    setState(() {
      _result = output;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد sitemap.xml',
        'urls': 'روابط الموقع (واحد في كل سطر)',
        'freq': 'تردد التحديث',
        'generate': 'توليد Sitemap',
        'copy': 'تم النسخ!',
        'daily': 'يومي', 'weekly': 'أسبوعي', 'monthly': 'شهري',
      },
      'en': {
        'title': 'Sitemap.xml Generator',
        'urls': 'Site URLs (one per line)',
        'freq': 'Change Frequency',
        'generate': 'Generate Sitemap',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Générateur de Sitemap',
        'urls': 'URLs du site (une par ligne)',
        'freq': 'Fréquence de changement',
        'generate': 'Générer Sitemap',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _urlsController,
                      maxLines: 5,
                      style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 13),
                      decoration: InputDecoration(
                        labelText: _t('urls'),
                        labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(_t('freq'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    DropdownButton<String>(
                      value: _frequency,
                      isExpanded: true,
                      dropdownColor: AppTheme.surfaceDark,
                      items: ['daily', 'weekly', 'monthly'].map((String val) {
                        return DropdownMenuItem<String>(
                          value: val,
                          child: Text(_t(val), style: const TextStyle(color: AppTheme.accentGold)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _frequency = val!),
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
                      maxLines: 10,
                      style: const TextStyle(color: Colors.white70, fontFamily: 'monospace', fontSize: 12),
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
