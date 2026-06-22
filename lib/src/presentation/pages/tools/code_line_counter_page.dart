import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class CodeLineCounterPage extends StatefulWidget {
  const CodeLineCounterPage({super.key});

  @override
  State<CodeLineCounterPage> createState() => _CodeLineCounterPageState();
}

class _CodeLineCounterPageState extends State<CodeLineCounterPage> {
  final TextEditingController _controller = TextEditingController();
  int _lines = 0;
  int _words = 0;
  int _chars = 0;
  int _functions = 0;
  int _comments = 0;

  void _analyze(String text) {
    if (text.isEmpty) {
      setState(() {
        _lines = _words = _chars = _functions = _comments = 0;
      });
      return;
    }

    final linesList = text.split('\n');
    setState(() {
      _lines = linesList.length;
      _chars = text.length;
      _words = text.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).length;
      _functions = RegExp(r'(void|int|String|def|function|async)\s+\w+\s*\(').allMatches(text).length;
      _comments = RegExp(r'(//|#|/\*|--|%)').allMatches(text).length;
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'عداد أسطر الكود',
        'hint': 'ألصق الكود الخاص بك هنا للتحليل...',
        'stats': 'الإحصائيات التحليلية:',
        'lines': 'عدد الأسطر',
        'words': 'عدد الكلمات',
        'chars': 'عدد الأحرف',
        'functions': 'عدد الدوال (تقريبي)',
        'comments': 'عدد التعليقات',
      },
      'en': {
        'title': 'Code Line Counter',
        'hint': 'Paste your code here to analyze...',
        'stats': 'Analytical Statistics:',
        'lines': 'Total Lines',
        'words': 'Total Words',
        'chars': 'Total Characters',
        'functions': 'Functions Count',
        'comments': 'Comments Count',
      },
      'fr': {
        'title': 'Compteur de lignes',
        'hint': 'Collez votre code ici...',
        'stats': 'Statistiques analytiques :',
        'lines': 'Lignes totales',
        'words': 'Mots totaux',
        'chars': 'Caractères totaux',
        'functions': 'Nombre de fonctions',
        'comments': 'Nombre de commentaires',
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
              TextField(
                controller: _controller,
                maxLines: 10,
                style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 13),
                onChanged: _analyze,
                decoration: InputDecoration(
                  hintText: _t('hint'),
                  hintStyle: const TextStyle(color: Colors.white24),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  const Icon(Remix.bar_chart_2_line, color: AppTheme.accentGold, size: 18),
                  const SizedBox(width: 12),
                  Text(_t('stats'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 20),
              _buildStatCard(_t('lines'), "$_lines", Remix.list_check),
              _buildStatCard(_t('words'), "$_words", Remix.text_spacing),
              _buildStatCard(_t('chars'), "$_chars", Remix.character_recognition_line),
              _buildStatCard(_t('functions'), "$_functions", Remix.function_line),
              _buildStatCard(_t('comments'), "$_comments", Remix.chat_3_line),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.accentGold.withValues(alpha: 0.5), size: 20),
            const SizedBox(width: 16),
            Text(label, style: const TextStyle(color: Colors.white70)),
            const Spacer(),
            Text(value, style: const TextStyle(color: AppTheme.accentGold, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
