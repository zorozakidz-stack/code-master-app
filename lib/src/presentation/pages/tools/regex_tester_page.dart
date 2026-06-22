import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class RegexTesterPage extends StatefulWidget {
  const RegexTesterPage({super.key});

  @override
  State<RegexTesterPage> createState() => _RegexTesterPageState();
}

class _RegexTesterPageState extends State<RegexTesterPage> {
  final TextEditingController _regexController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  List<String> _matches = [];
  String _error = "";

  void _test() {
    String pattern = _regexController.text;
    String text = _textController.text;
    if (pattern.isEmpty || text.isEmpty) return;

    try {
      final regex = RegExp(pattern);
      final matches = regex.allMatches(text);
      setState(() {
        _matches = matches.map((m) => text.substring(m.start, m.end)).toList();
        _error = "";
      });
    } catch (e) {
      setState(() {
        _matches = [];
        _error = "Invalid Regular Expression";
      });
    }
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {
        'title': 'مختبر Regex',
        'regex': 'التعبير النمطي (Pattern)',
        'text': 'النص للاختبار (Subject)',
        'test': 'فحص التطابق',
        'found': 'تم العثور على {} تطابقات',
        'error': 'خطأ في صياغة التعبير',
      },
      'en': {
        'title': 'Regex Tester',
        'regex': 'Regular Expression',
        'text': 'Test Text',
        'test': 'Test Pattern',
        'found': 'Found {} matches',
        'error': 'Invalid Regex Pattern',
      },
      'fr': {
        'title': 'Testeur de Regex',
        'regex': 'Expression régulière',
        'text': 'Texte de test',
        'test': 'Tester le motif',
        'found': '{} correspondances trouvées',
        'error': 'Motif Regex invalide',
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
                    TextField(
                      controller: _regexController,
                      style: const TextStyle(color: AppTheme.accentGold, fontFamily: 'monospace'),
                      decoration: InputDecoration(
                        labelText: _t('regex'),
                        labelStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(Remix.braces_line, color: AppTheme.accentGold),
                      ),
                      onChanged: (val) => _test(),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _textController,
                      maxLines: 4,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: _t('text'),
                        labelStyle: const TextStyle(color: Colors.white54),
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
                      ),
                      onChanged: (val) => _test(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              if (_error.isNotEmpty)
                Text(_error, style: const TextStyle(color: AppTheme.errorRed, fontWeight: FontWeight.bold)),
              if (_matches.isNotEmpty) ...[
                Row(
                  children: [
                    const Icon(Remix.check_double_line, color: AppTheme.successGreen, size: 18),
                    const SizedBox(width: 12),
                    Text(
                      _t('found').replaceFirst('{}', _matches.length.toString()),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _matches.length,
                  itemBuilder: (context, index) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      _matches[index],
                      style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
                    ),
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
