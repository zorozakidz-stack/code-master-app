import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class HangmanPage extends StatefulWidget {
  const HangmanPage({super.key});

  @override
  State<HangmanPage> createState() => _HangmanPageState();
}

class _HangmanPageState extends State<HangmanPage> {
  static const int _maxWrong = 6;

  static const Map<String, Map<String, String>> _wordData = {
    'Python': {
      'PRINT': 'إخراج النص إلى الشاشة',
      'DEF': 'تعريف دالة',
      'CLASS': 'إنشاء كائن',
      'IMPORT': 'استيراد مكتبة',
      'RETURN': 'إرجاع قيمة من دالة',
      'WHILE': 'حلقة تكرارية',
      'INPUT': 'إدخال من المستخدم',
      'FLOAT': 'رقم عشري',
      'RANGE': 'توليد سلسلة أرقام',
      'LAMBDA': 'دالة مجهولة',
    },
    'JavaScript': {
      'CONST': 'ثابت لا يتغير',
      'AWAIT': 'انتظار عملية غير متزامنة',
      'PROMISE': 'وعد بعملية مستقبلية',
      'ARROW': 'دالة سهمية',
      'FETCH': 'جلب بيانات من الخادم',
      'ARRAY': 'مصفوفة عناصر',
      'SCOPE': 'نطاق المتغيرات',
      'REDUCE': 'دمج عناصر المصفوفة',
      'SPLICE': 'تعديل محتوى المصفوفة',
      'MAP': 'تحويل عناصر المصفوفة',
    },
    'Java': {
      'PUBLIC': 'معدل وصول عام',
      'STATIC': 'عضو ثابت في الفئة',
      'VOID': 'نوع إرجاع فارغ',
      'THROWS': 'إعلان استثناء',
      'FINAL': 'ثابت لا يمكن تغييره',
      'PACKAGE': 'حزمة تنظيم الكود',
      'RETURN': 'إرجاع قيمة',
      'THREAD': 'خيط تنفيذ متوازي',
      'EXTENDS': 'وراثة من فئة أخرى',
    },
    'C++': {
      'VECTOR': 'مصفوفة ديناميكية',
      'POINTER': 'مؤشر لعنوان ذاكرة',
      'TEMPLATE': 'قالب عام للبرمجة',
      'NAMESPACE': 'مساحة أسماء',
      'HEADER': 'ملف تعريف المكتبة',
      'STRUCT': 'هيكل بيانات',
      'INCLUDE': 'تضمين مكتبة',
      'VIRTUAL': 'دالة افتراضية للتوريث',
      'DELETE': 'حذف كائن من الذاكرة',
      'CONST': 'ثابت لا يتغير',
    },
    'Dart': {
      'FUTURE': 'عملية غير متزامنة',
      'STREAM': 'تيار بيانات متسلسل',
      'WIDGET': 'عنصر واجهة مستخدم',
      'STATE': 'حالة المكون',
      'FLUTTER': 'إطار تطوير التطبيقات',
      'ASYNC': 'عملية غير متزامنة',
      'CONST': 'ثابت في وقت الترجمة',
      'FACTORY': 'مصنع إنشاء كائنات',
      'MIXIN': 'خلط الخصائص بين الفئات',
      'EXTENDS': 'وراثة من فئة أخرى',
    },
    'HTML': {
      'DIV': 'قسم عام في الصفحة',
      'HEADER': 'رأس الصفحة',
      'FOOTER': 'تذييل الصفحة',
      'SECTION': 'قسم محتوى',
      'ARTICLE': 'مقالة مستقلة',
      'BUTTON': 'زر تفاعلي',
      'FORM': 'نموذج إدخال بيانات',
      'TABLE': 'جدول بيانات',
      'STYLE': 'تنسيق العناصر',
      'SCRIPT': 'كود برمجي في الصفحة',
    },
    'CSS': {
      'FLEXBOX': 'تخطيط مرن للعناصر',
      'GRID': 'شبكة تخطيط ثنائية الأبعاد',
      'MARGIN': 'هوامش خارجية',
      'PADDING': 'حشوة داخلية',
      'BORDER': 'حدود العنصر',
      'ANIMATE': 'تحريك العناصر',
      'MEDIA': 'استعلام وسائط متجاوب',
      'HOVER': 'حالة تمرير المؤشر',
      'CURSOR': 'شكل مؤشر الفأرة',
      'OPACITY': 'شفافية العنصر',
    },
    'SQL': {
      'SELECT': 'جلب بيانات من قاعدة البيانات',
      'INSERT': 'إضافة سجل جديد',
      'DELETE': 'حذف سجلات',
      'CREATE': 'إنشاء جدول جديد',
      'ALTER': 'تعديل هيكل الجدول',
      'UPDATE': 'تحديث البيانات',
      'WHERE': 'شرط لتصفية النتائج',
      'TABLE': 'جدول في قاعدة البيانات',
      'INDEX': 'فهرس لتسريع البحث',
      'UNION': 'دمج نتائج استعلامات',
    },
    'Linux': {
      'GREP': 'بحث في النصوص',
      'CHMOD': 'تغيير صلاحيات الملف',
      'CURL': 'أداة نقل البيانات',
      'SSH': 'اتصال آمن عن بعد',
      'BASH': 'مفسر الأوامر',
      'SED': 'محرر نصوص متدفق',
      'AWK': 'لغة معالجة نصوص',
      'FIND': 'بحث عن ملفات',
      'SORT': 'ترتيب الأسطر',
      'TAR': 'أداة ضغط الملفات',
    },
    'Git': {
      'COMMIT': 'حفظ التغييرات في المستودع',
      'BRANCH': 'فرع مستقل من الكود',
      'MERGE': 'دمج الفروع',
      'CLONE': 'نسخ مستودع عن بعد',
      'STASH': 'حفظ مؤقت للتغييرات',
      'PUSH': 'رفع التغييرات للخادم',
      'PULL': 'سحب التغييرات من الخادم',
      'REMOTE': 'مستودع عن بعد',
      'FETCH': 'جلب التغييرات بدون دمج',
      'REBASE': 'إعادة تطبيق التغييرات',
    },
  };

  static const List<String> _hangmanStages = [
    '🤗',
    '🙂',
    '😅',
    '😟',
    '😰',
    '😨',
    '💀',
  ];

  late String _selectedCategory;
  late String _currentWord;
  late String _currentHint;
  late Set<String> _guessedLetters;
  int _wrongGuesses = 0;
  int _score = 0;
  int _bestScore = 0;
  int _round = 1;
  bool _gameOver = false;
  bool _wordGuessed = false;
  final Set<String> _usedWords = {};
  bool _dialogShown = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _selectedCategory = _wordData.keys.first;
    _loadBestScore();
    _startNewWord();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _loadBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _bestScore = prefs.getInt('hangman_best_score') ?? 0;
    });
  }

  Future<void> _saveScore() async {
    final prefs = await SharedPreferences.getInstance();
    if (_score > _bestScore) {
      await prefs.setInt('hangman_best_score', _score);
      setState(() {
        _bestScore = _score;
      });
    }
  }

  void _startNewWord() {
    final words = _wordData[_selectedCategory]!;
    final available = words.keys.where((w) => !_usedWords.contains(w)).toList();
    if (available.isEmpty) {
      _usedWords.clear();
    }
    final pool = available.isEmpty ? words.keys.toList() : available;
    final random = Random();
    final word = pool[random.nextInt(pool.length)];

    setState(() {
      _currentWord = word;
      _currentHint = words[word]!;
      _guessedLetters = {};
      _wrongGuesses = 0;
      _wordGuessed = false;
      _gameOver = false;
      _dialogShown = false;
      _usedWords.add(word);
    });
  }

  void _guessLetter(String letter) {
    if (_gameOver || _wordGuessed || _guessedLetters.contains(letter)) return;

    setState(() {
      _guessedLetters.add(letter);
      if (!_currentWord.contains(letter)) {
        _wrongGuesses++;
        if (_wrongGuesses >= _maxWrong) {
          _gameOver = true;
        }
      } else {
        _checkWordComplete();
      }
    });

    if (_gameOver || _wordGuessed) {
      _saveScore();
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _showGameOverDialog();
      });
    }
  }

  void _checkWordComplete() {
    final allLetters = _currentWord.split('').toSet();
    if (allLetters.every((l) => _guessedLetters.contains(l))) {
      _wordGuessed = true;
      _score += _currentWord.length;
    }
  }

  void _onCategoryChanged(String category) {
    setState(() {
      _selectedCategory = category;
      _usedWords.clear();
    });
    _startNewWord();
  }

  Future<void> _onRefresh() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        title: const Text('إعادة تشغيل اللعبة', style: TextStyle(color: Colors.white)),
        content: const Text('سيتم إعادة تشغيل اللعبة من البداية. هل أنت متأكد؟',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGold,
                foregroundColor: Colors.black),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() {
        _score = 0;
        _round = 1;
        _usedWords.clear();
      });
      _startNewWord();
    }
  }

  void _showGameOverDialog() {
    if (_dialogShown) return;
    _dialogShown = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        title: Text(
          _wordGuessed ? 'أحسنت!' : 'انتهت اللعبة!',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _wordGuessed ? '🎉 لقد فزت! كلمة رائعة!' : '💀 لقد خسرت! حاول مرة أخرى',
              style: const TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 16),
            Text(
              '$_currentWord',
              style: const TextStyle(
                color: AppTheme.accentGold,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'النقاط: $_score',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _saveScore();
              context.pop();
            },
            child: const Text('خروج', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _round++;
                _usedWords.clear();
              });
              _startNewWord();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentGold,
              foregroundColor: Colors.black,
            ),
            child: const Text('لعب مرة أخرى'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            color: AppTheme.accentGold,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildAppBar(),
                  const SizedBox(height: 16),
                  _buildCategoryChips(),
                  const SizedBox(height: 20),
                  _buildHangmanDisplay(),
                  const SizedBox(height: 20),
                  _buildWordDisplay(),
                  const SizedBox(height: 16),
                  _buildHint(),
                  const SizedBox(height: 20),
                  _buildLetterButtons(),
                  const SizedBox(height: 20),
                  _buildStats(),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () {
              _saveScore();
              context.pop();
            },
          ),
          Expanded(
            child: Text(
              'لعبة الرجل المشنوق - الذكاء الاصطناعي',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentGold.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Remix.star_fill, color: AppTheme.accentGold, size: 16),
                const SizedBox(width: 4),
                Text(
                  '$_score',
                  style: const TextStyle(
                    color: AppTheme.accentGold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    final categories = _wordData.keys.toList();
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = cat == _selectedCategory;
          return GestureDetector(
            onTap: () => _onCategoryChanged(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.accentGold
                    : Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppTheme.accentGold : Colors.white24,
                ),
              ),
              child: Text(
                cat,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHangmanDisplay() {
    return GlassCard(
      child: Column(
        children: [
          Text(
            _hangmanStages[_wrongGuesses],
            style: const TextStyle(fontSize: 80),
          ).animate().shake(),
          const SizedBox(height: 8),
          Text(
            'محاولات خاطئة: $_wrongGuesses / $_maxWrong',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'الجولة: $_round',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildWordDisplay() {
    final displayWord = _currentWord
        .split('')
        .map((c) => _guessedLetters.contains(c) ? c : '_')
        .join(' ');

    return GlassCard(
      child: Center(
        child: Text(
          displayWord,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 8,
          ),
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildHint() {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Icon(Remix.information_line, color: AppTheme.accentGold, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'تلميح: $_currentHint',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildLetterButtons() {
    const letters = [
      'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M',
      'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: letters.map((letter) {
        final isGuessed = _guessedLetters.contains(letter);
        final isCorrect = _currentWord.contains(letter);

        Color bgColor;
        Color textColor;
        bool enabled;

        if (isGuessed) {
          if (isCorrect) {
            bgColor = AppTheme.successGreen.withValues(alpha: 0.3);
            textColor = AppTheme.successGreen;
          } else {
            bgColor = AppTheme.errorRed.withValues(alpha: 0.3);
            textColor = AppTheme.errorRed;
          }
          enabled = false;
        } else {
          bgColor = Colors.white.withValues(alpha: 0.1);
          textColor = Colors.white;
          enabled = true;
        }

        return GestureDetector(
          onTap: enabled ? () => _guessLetter(letter) : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isGuessed
                    ? textColor.withValues(alpha: 0.3)
                    : Colors.white24,
              ),
            ),
            child: Center(
              child: Text(
                letter,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildStats() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(Remix.star_fill, 'النقاط', '$_score', AppTheme.accentGold),
        _buildStatItem(Remix.trophy_fill, 'الأفضل', '$_bestScore', AppTheme.accentGold),
        _buildStatItem(Remix.refresh_line, 'الجولة', '$_round', Colors.white70),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value, Color color) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
