import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class PageSpeedSimulatorPage extends StatefulWidget {
  const PageSpeedSimulatorPage({super.key});

  @override
  State<PageSpeedSimulatorPage> createState() => _PageSpeedSimulatorPageState();
}

class _PageSpeedSimulatorPageState extends State<PageSpeedSimulatorPage> {
  final TextEditingController _urlController = TextEditingController();
  bool _isAnalyzing = false;
  Map<String, dynamic>? _results;

  void _analyze() async {
    if (_urlController.text.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
      _results = null;
    });

    await Future.delayed(const Duration(seconds: 3));

    setState(() {
      _isAnalyzing = false;
      _results = {
        'performance': 85,
        'accessibility': 92,
        'bestPractices': 88,
        'seo': 95,
        'tips': [
          'Optimize images for faster loading.',
          'Minimize main-thread work.',
          'Reduce JavaScript execution time.',
        ]
      };
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'محاكي سرعة الموقع',
        'hint': 'أدخل رابط الموقع (مثلاً: example.com)',
        'analyze': 'بدء التحليل',
        'analyzing': 'جاري تحليل الأداء...',
        'perf': 'الأداء (Performance)',
        'acc': 'الوصول (Accessibility)',
        'best': 'أفضل الممارسات',
        'seo': 'SEO',
        'tips': 'نصائح للتحسين:',
      },
      'en': {
        'title': 'PageSpeed Simulator',
        'hint': 'Enter URL (e.g., example.com)',
        'analyze': 'Start Analysis',
        'analyzing': 'Analyzing performance...',
        'perf': 'Performance',
        'acc': 'Accessibility',
        'best': 'Best Practices',
        'seo': 'SEO',
        'tips': 'Optimization Tips:',
      },
      'fr': {
        'title': 'Simulateur PageSpeed',
        'hint': 'Entrez l\'URL (ex: example.com)',
        'analyze': 'Analyser',
        'analyzing': 'Analyse en cours...',
        'perf': 'Performance',
        'acc': 'Accessibilité',
        'best': 'Bonnes pratiques',
        'seo': 'SEO',
        'tips': 'Conseils d\'optimisation :',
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
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _urlController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: _t('hint'),
                          hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                          prefixIcon: const Icon(Remix.speed_line, color: AppTheme.accentGold),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isAnalyzing ? null : _analyze,
                      icon: const Icon(Remix.play_fill, color: AppTheme.accentGold),
                    ),
                  ],
                ),
              ),
              if (_isAnalyzing)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(color: AppTheme.accentGold),
                      const SizedBox(height: 24),
                      Text(_t('analyzing'), style: const TextStyle(color: Colors.white54)),
                    ],
                  ),
                ),
              if (_results != null) ...[
                const SizedBox(height: 48),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildScoreCard(_t('perf'), _results!['performance'], AppTheme.accentGold),
                    _buildScoreCard(_t('acc'), _results!['accessibility'], AppTheme.successGreen),
                    _buildScoreCard(_t('best'), _results!['bestPractices'], AppTheme.accentGold),
                    _buildScoreCard(_t('seo'), _results!['seo'], AppTheme.successGreen),
                  ],
                ),
                const SizedBox(height: 40),
                Row(
                  children: [
                    const Icon(Remix.lightbulb_line, color: AppTheme.accentGold, size: 18),
                    const SizedBox(width: 12),
                    Text(_t('tips'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                ...(_results!['tips'] as List<String>).map((tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      const Icon(Remix.checkbox_circle_line, color: AppTheme.successGreen, size: 16),
                      const SizedBox(width: 12),
                      Expanded(child: Text(tip, style: const TextStyle(color: Colors.white70, fontSize: 13))),
                    ],
                  ),
                )),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(String label, int score, Color color) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 6,
                  backgroundColor: Colors.white10,
                  color: color,
                ),
              ),
              Text("$score", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
