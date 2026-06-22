import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'dart:math' as math;
import '../../../config/theme.dart';
import '../../widgets/glass_card.dart';

class TechQuoteGeneratorPage extends StatefulWidget {
  const TechQuoteGeneratorPage({super.key});

  @override
  State<TechQuoteGeneratorPage> createState() => _TechQuoteGeneratorPageState();
}

class _TechQuoteGeneratorPageState extends State<TechQuoteGeneratorPage> {
  late Map<String, String> _currentQuote;
  
  final List<Map<String, String>> _quotes = [
    {"ar": "البرمجة ليست عن الكود، بل عن حل المشكلات.", "en": "Programming isn't about code, it's about solving problems.", "fr": "La programmation ne concerne pas le code, mais la résolution de problèmes.", "author": "Anonymous"},
    {"ar": "أفضل وقت لزراعة شجرة كان قبل 20 سنة. ثاني أفضل وقت هو الآن.", "en": "The best time to plant a tree was 20 years ago. The second best time is now.", "fr": "Le meilleur moment pour planter un arbre était il y a 20 ans. Le deuxième est maintenant.", "author": "Chinese Proverb"},
    {"ar": "الكود النظيف يقرأ مثل النثر الجيد.", "en": "Clean code always looks like it was written by someone who cares.", "fr": "Le code propre se lit comme de la bonne prose.", "author": "Robert C. Martin"},
    {"ar": "الكمبيوتر يفعل ما تأمره به، وليس ما تريده منه.", "en": "Computers do what you tell them to do, not what you want them to do.", "fr": "L'ordinateur fait ce que vous lui dites, pas ce que vous voulez.", "author": "Anonymous"},
    {"ar": "أولاً، حل المشكلة. ثم، اكتب الكود.", "en": "First, solve the problem. Then, write the code.", "fr": "D'abord, résolvez le problème. Ensuite, écrivez le code.", "author": "John Johnson"},
    {"ar": "التجربة هي الاسم الذي يطلقه الجميع على أخطائهم.", "en": "Experience is the name everyone gives to their mistakes.", "fr": "L'expérience est le nom que chacun donne à ses erreurs.", "author": "Oscar Wilde"},
    {"ar": "البساطة هي قمة التعقيد.", "en": "Simplicity is the ultimate sophistication.", "fr": "La simplicité est la sophistication suprême.", "author": "Leonardo da Vinci"},
    {"ar": "البرمجيات تأكل العالم.", "en": "Software is eating the world.", "fr": "Le logiciel dévore le monde.", "author": "Marc Andreessen"},
    {"ar": "كودك هو توقيعك.", "en": "Your code is your signature.", "fr": "Votre code est votre signature.", "author": "Anonymous"},
    {"ar": "الابتكار يميز بين القائد والتابع.", "en": "Innovation distinguishes between a leader and a follower.", "fr": "L'innovation distingue un leader d'un suiveur.", "author": "Steve Jobs"},
    {"ar": "التكنولوجيا هي سحر العصر الحديث.", "en": "Technology is the magic of the modern age.", "fr": "La technologie est la magie de l'ère moderne.", "author": "Anonymous"},
    {"ar": "اجعلها تعمل، اجعلها صحيحة، اجعلها سريعة.", "en": "Make it work, make it right, make it fast.", "fr": "Faites-le fonctionner, faites-le bien, faites-le vite.", "author": "Kent Beck"},
    {"ar": "البرمجة فن من فنون حل المشكلات.", "en": "Programming is the art of problem solving.", "fr": "La programmation est l'art de résoudre des problèmes.", "author": "Anonymous"},
    {"ar": "لا تخف من الفشل، بل خف من عدم المحاولة.", "en": "Don't be afraid of failure, be afraid of not trying.", "fr": "N'ayez pas peur de l'échec, ayez peur de ne pas essayer.", "author": "Anonymous"},
    {"ar": "المستقبل ينتمي لأولئك الذين يتعلمون مهارات جديدة.", "en": "The future belongs to those who learn new skills.", "fr": "L'avenir appartient à ceux qui apprennent de nouvelles compétences.", "author": "Anonymous"},
    {"ar": "الكود لا يكذب، التعليقات تفعل أحياناً.", "en": "Code never lies, comments sometimes do.", "fr": "Le code ne ment jamais, les commentaires parfois.", "author": "Ron Jeffries"},
    {"ar": "الوقت هو أثمن مورد للمبرمج.", "en": "Time is the most valuable resource for a programmer.", "fr": "Le temps est la ressource la plus précieuse pour un programmeur.", "author": "Anonymous"},
    {"ar": "تعلم البرمجة هو تعلم التفكير.", "en": "Learning to code is learning how to think.", "fr": "Apprendre à coder, c'est apprendre à penser.", "author": "Steve Jobs"},
    {"ar": "البرمجة هي لغة الإمكانات.", "en": "Programming is the language of possibilities.", "fr": "La programmation est le langage des possibilités.", "author": "Anonymous"},
    {"ar": "ابق فضولياً، ابق جائعاً.", "en": "Stay hungry, stay foolish.", "fr": "Restez affamés, restez fous.", "author": "Steve Jobs"},
  ];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    setState(() {
      _currentQuote = _quotes[math.Random().nextInt(_quotes.length)];
    });
  }

  String _t(String key) {
    final lang = Localizations.localeOf(context).languageCode;
    final Map<String, Map<String, String>> translations = {
      'ar': {'title': 'اقتباسات تقنية ملهمة', 'next': 'اقتباس آخر'},
      'en': {'title': 'Inspiring Tech Quotes', 'next': 'Next Quote'},
      'fr': {'title': 'Citations Tech', 'next': 'Suivante'},
    };
    return translations[lang]?[key] ?? translations['en']![key] ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(_t('title'))),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Remix.double_quotes_l, color: AppTheme.accentGold, size: 48),
              const SizedBox(height: 32),
              GlassCard(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Text(
                      _currentQuote[lang] ?? _currentQuote['en']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "- ${_currentQuote['author']}",
                      style: const TextStyle(color: AppTheme.accentGold, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              ElevatedButton(
                onPressed: _refresh,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Remix.refresh_line),
                    const SizedBox(width: 12),
                    Text(_t('next'), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
