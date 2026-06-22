import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class ImageToBase64Page extends StatefulWidget {
  const ImageToBase64Page({super.key});

  @override
  State<ImageToBase64Page> createState() => _ImageToBase64PageState();
}

class _ImageToBase64PageState extends State<ImageToBase64Page> {
  String _base64Result = "";
  bool _isConverting = false;

  void _simulatePickAndConvert() async {
    setState(() => _isConverting = true);
    
    // Simulate picking and processing time
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _isConverting = false;
      _base64Result = "data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==";
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محول الصور إلى Base64',
        'pick': 'اختر صورة (محاكاة)',
        'convert': 'بدء التحويل',
        'result': 'كود Base64 الناتج',
        'copy': 'تم نسخ الكود!',
        'note': 'ملاحظة: هذه محاكاة لعملية التحويل لغرض العرض التقني.',
      },
      'en': {
        'title': 'Image to Base64 Converter',
        'pick': 'Pick Image (Simulation)',
        'convert': 'Start Conversion',
        'result': 'Generated Base64 Code',
        'copy': 'Code Copied!',
        'note': 'Note: This is a simulation for technical demonstration.',
      },
      'fr': {
        'title': 'Image vers Base64',
        'pick': 'Choisir Image (Simulé)',
        'convert': 'Convertir',
        'result': 'Code Base64 généré',
        'copy': 'Code copié !',
        'note': 'Note : Ceci est une simulation pour démonstration.',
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
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const Icon(Remix.image_2_line, color: AppTheme.accentGold, size: 64),
                    const SizedBox(height: 24),
                    Text(_t('note'), style: const TextStyle(color: Colors.white38, fontSize: 11), textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _isConverting ? null : _simulatePickAndConvert,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                      child: Text(_t('pick')),
                    ),
                  ],
                ),
              ),
              if (_isConverting) ...[
                const SizedBox(height: 48),
                const CircularProgressIndicator(color: AppTheme.accentGold),
              ],
              if (_base64Result.isNotEmpty) ...[
                const SizedBox(height: 48),
                Row(
                  children: [
                    const Icon(Remix.code_s_slash_line, color: AppTheme.accentGold, size: 18),
                    const SizedBox(width: 12),
                    Text(_t('result'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Stack(
                  children: [
                    TextField(
                      controller: TextEditingController(text: _base64Result),
                      readOnly: true,
                      maxLines: 8,
                      style: const TextStyle(color: AppTheme.successGreen, fontFamily: 'monospace', fontSize: 10),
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
                          Clipboard.setData(ClipboardData(text: _base64Result));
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
