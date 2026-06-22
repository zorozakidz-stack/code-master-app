import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:math' as math;
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class QrGeneratorPage extends StatefulWidget {
  const QrGeneratorPage({super.key});

  @override
  State<QrGeneratorPage> createState() => _QrGeneratorPageState();
}

class _QrGeneratorPageState extends State<QrGeneratorPage> {
  final TextEditingController _controller = TextEditingController();
  bool _showQr = false;

  void _generate() {
    if (_controller.text.isNotEmpty) {
      setState(() => _showQr = true);
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مولد رموز QR',
        'hint': 'أدخل النص أو الرابط هنا...',
        'generate': 'توليد الرمز',
        'download': 'تحميل الصورة',
      },
      'en': {
        'title': 'QR Code Generator',
        'hint': 'Enter text or URL here...',
        'generate': 'Generate QR',
        'download': 'Download Image',
      },
      'fr': {
        'title': 'Générateur de QR Code',
        'hint': 'Entrez le texte ou l\'URL...',
        'generate': 'Générer QR',
        'download': 'Télécharger l\'image',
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
                  children: [
                    TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: _t('hint'),
                        hintStyle: const TextStyle(color: Colors.white24),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _generate,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                      child: Text(_t('generate')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
              if (_showQr)
                Column(
                  children: [
                    Container(
                      width: 240,
                      height: 240,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 20)],
                      ),
                      child: CustomPaint(
                        painter: QrMockPainter(),
                      ),
                    ),
                    const SizedBox(height: 32),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Remix.download_2_line),
                      label: Text(_t('download')),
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

class QrMockPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    // Draw 3 position detection patterns
    _drawPattern(canvas, 0, 0, 50, paint);
    _drawPattern(canvas, size.width - 50, 0, 50, paint);
    _drawPattern(canvas, 0, size.height - 50, 50, paint);

    // Draw random dots to simulate QR data
    final random = math.Random(42); 
    double cellSize = 6.0;
    for (double x = 0; x < size.width; x += cellSize) {
      for (double y = 0; y < size.height; y += cellSize) {
        if (x < 60 && y < 60) continue;
        if (x > size.width - 60 && y < 60) continue;
        if (x < 60 && y > size.height - 60) continue;
        if (random.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(x, y, cellSize - 1, cellSize - 1), paint);
        }
      }
    }
  }

  void _drawPattern(Canvas canvas, double x, double y, double size, Paint paint) {
    canvas.drawRect(Rect.fromLTWH(x, y, size, size), paint);
    paint.color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(x + 10, y + 10, size - 20, size - 20), paint);
    paint.color = Colors.black;
    canvas.drawRect(Rect.fromLTWH(x + 15, y + 15, size - 30, size - 30), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
