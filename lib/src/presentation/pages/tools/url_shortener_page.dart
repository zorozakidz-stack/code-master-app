import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class UrlShortenerPage extends StatefulWidget {
  const UrlShortenerPage({super.key});

  @override
  State<UrlShortenerPage> createState() => _UrlShortenerPageState();
}

class _UrlShortenerPageState extends State<UrlShortenerPage> {
  final TextEditingController _urlController = TextEditingController();
  String _shortUrl = "";
  bool _isLoading = false;

  void _shorten() async {
    String url = _urlController.text.trim();
    if (url.isEmpty) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isLoading = false;
      _shortUrl = "https://code.ms/${url.length}x${DateTime.now().millisecond}";
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مختصر روابط URL',
        'hint': 'أدخل الرابط الطويل هنا...',
        'shorten': 'اختصار الرابط',
        'result': 'الرابط المختصر:',
        'copy': 'تم النسخ!',
      },
      'en': {
        'title': 'URL Shortener',
        'hint': 'Enter long URL here...',
        'shorten': 'Shorten URL',
        'result': 'Shortened URL:',
        'copy': 'Copied!',
      },
      'fr': {
        'title': 'Raccourcisseur d\'URL',
        'hint': 'Entrez l\'URL longue...',
        'shorten': 'Raccourcir l\'URL',
        'result': 'URL raccourcie :',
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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _urlController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: _t('hint'),
                        hintStyle: const TextStyle(color: Colors.white24),
                        prefixIcon: const Icon(Remix.link, color: AppTheme.accentGold),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _shorten,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                      child: _isLoading 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                        : Text(_t('shorten')),
                    ),
                  ],
                ),
              ),
              if (_shortUrl.isNotEmpty) ...[
                const SizedBox(height: 48),
                Text(_t('result'), style: const TextStyle(color: Colors.white54)),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _shortUrl,
                          style: const TextStyle(color: AppTheme.accentGold, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Remix.file_copy_line, color: Colors.white38),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _shortUrl));
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_t('copy'))));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Remix.share_line, color: Colors.white38),
                        onPressed: () {},
                      ),
                    ],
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
