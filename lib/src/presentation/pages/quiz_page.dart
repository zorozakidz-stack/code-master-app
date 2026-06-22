import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/models/quiz_model.dart';
import '../../data/repositories/lesson_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/datasources/local/curriculum_local_data_source.dart';
import '../widgets/glass_card.dart';

class QuizPage extends StatefulWidget {
  final String lessonId;

  const QuizPage({super.key, required this.lessonId});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _OptionEntry {
  final String letter;
  final String text;
  _OptionEntry(this.letter, this.text);
}

class _QuizPageState extends State<QuizPage> {
  List<QuizModel> _quizzes = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  String? _selectedOption;
  bool? _isCorrect;
  final _random = Random();
  List<List<_OptionEntry>> _shuffledOptions = [];

  bool _randomQuiz = false;
  int _randomCorrectCount = 0;
  final int _randomQuizCount = 5;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    final quizzes = await sl<LessonRepository>().getQuizzesByLesson(widget.lessonId);
    setState(() {
      _quizzes = quizzes;
      _shuffledOptions = quizzes.map((q) {
        final entries = [
          _OptionEntry('A', q.optionA),
          _OptionEntry('B', q.optionB),
          _OptionEntry('C', q.optionC),
          _OptionEntry('D', q.optionD),
        ]..shuffle(_random);
        return entries;
      }).toList();
      _isLoading = false;
    });
  }

  Future<void> _startRandomQuiz() async {
    final db = await DatabaseHelper.instance.database;
    if (db == null) return;

    final completedMaps = await db.query('lessons', where: 'is_completed = 1', columns: ['id']);
    final completedIds = completedMaps.map((m) => m['id'] as String).toList();
    if (completedIds.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد دروس مكتملة بعد. أكمل بعض الدروس أولاً!'), behavior: SnackBarBehavior.floating),
        );
      }
      return;
    }

    final curriculum = CurriculumLocalDataSource();
    final Map<String, List<QuizModel>> courseQuizzes = {};

    for (final lessonId in completedIds) {
      try {
        final quizzes = await curriculum.getQuizzesByLesson(lessonId);
        if (quizzes.isNotEmpty) {
          final courseId = curriculum.getCourseIdForLesson(lessonId);
          courseQuizzes.putIfAbsent(courseId, () => []);
          courseQuizzes[courseId]!.addAll(quizzes);
        }
      } catch (_) {}
    }

    final allQuizzes = courseQuizzes.values.expand((q) => q).toList();
    if (allQuizzes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد أسئلة متاحة للدروس المكتملة.'), behavior: SnackBarBehavior.floating),
        );
      }
      return;
    }

    allQuizzes.shuffle(_random);
    final selected = allQuizzes.take(_randomQuizCount).toList();

    setState(() {
      _quizzes = selected;
      _shuffledOptions = selected.map((q) {
        final entries = [
          _OptionEntry('A', q.optionA),
          _OptionEntry('B', q.optionB),
          _OptionEntry('C', q.optionC),
          _OptionEntry('D', q.optionD),
        ]..shuffle(_random);
        return entries;
      }).toList();
      _randomQuiz = true;
      _randomCorrectCount = 0;
      _currentIndex = 0;
      _selectedOption = null;
      _isCorrect = null;
      _isLoading = false;
    });
  }

  void _checkAnswer(String option) {
    if (_isCorrect != null) return;
    
    final correct = option == _quizzes[_currentIndex].correctOption;
    
    if (correct) {
      HapticFeedback.lightImpact();
      if (_randomQuiz) _randomCorrectCount++;
    } else {
      HapticFeedback.vibrate();
    }

    setState(() {
      _selectedOption = option;
      _isCorrect = correct;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _quizzes.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
        _isCorrect = null;
      });
    } else {
      _finishQuiz();
    }
  }

  void _finishQuiz() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        title: Column(
          children: [
            const Icon(Remix.medal_fill, color: AppTheme.accentGold, size: 80)
                .animate().scale(duration: 800.ms, curve: Curves.easeOutBack)
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(delay: 2.seconds, duration: 2.seconds),
            const SizedBox(height: 24),
            Text(_randomQuiz ? 'نتيجة الاختبار العشوائي' : 'اكتمل الاختبار! 🎉', style: Theme.of(context).textTheme.displayLarge),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_randomQuiz) ...[
              Text(
                'الإجابات الصحيحة: $_randomCorrectCount من ${_quizzes.length}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '+${_randomCorrectCount * 7} XP  +${_randomCorrectCount * 5} عملات',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.accentGold, fontSize: 16),
              ),
            ] else ...[
              Text(
                'لقد أتممت جميع الأسئلة بنجاح وحققت تقدماً رائعاً في رحلتك البرمجية.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ],
        ),
        actions: [
          Center(
            child: SizedBox(
              width: 200,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  if (_randomQuiz) {
                    await sl<UserRepository>().addXP(_randomCorrectCount * 7);
                    await sl<UserRepository>().addCoins(_randomCorrectCount * 5);
                  } else {
                    await sl<UserRepository>().addCoins(3);
                  }
                  context.go('/home');
                },
                child: const Text('العودة للرئيسية'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_quizzes.isEmpty) return const Scaffold(body: Center(child: Text('No quizzes found')));

    final current = _quizzes[_currentIndex];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              _buildProgressBar(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
                  child: Column(
                    children: [
                      _buildQuestionHeader(current)
                          .animate().fadeIn().slideY(begin: 0.1, end: 0),
                      const SizedBox(height: 48), // Mission 1
                      ..._buildShuffledOptions(),
                      if (_isCorrect != null) ...[
                        const SizedBox(height: 32),
                        _buildExplanationCard(current)
                            .animate().fadeIn().slideY(begin: 0.2, end: 0),
                      ],
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
              if (_isCorrect != null)
                _buildNextButton(),
            ],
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
            onPressed: () => context.pop(),
          ),
          Text(_randomQuiz ? 'اختبار عشوائي' : 'اختبار سريع', style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            icon: const Icon(Remix.shuffle_line, color: AppTheme.accentGold, size: 24),
            onPressed: _randomQuiz ? null : _startRandomQuiz,
            tooltip: 'اختبار عشوائي',
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(3)),
          ),
          AnimatedContainer(
            duration: 500.ms,
            width: (MediaQuery.of(context).size.width - 48) * ((_currentIndex + 1) / _quizzes.length),
            decoration: BoxDecoration(
              gradient: AppTheme.goldGradient,
              borderRadius: BorderRadius.circular(3),
              boxShadow: [
                BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.4), blurRadius: 10, spreadRadius: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionHeader(QuizModel current) {
    return Column(
      children: [
        Text(
          "السؤال ${_currentIndex + 1} من ${_quizzes.length}", 
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Text(
          current.question, 
          style: Theme.of(context).textTheme.headlineLarge, 
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  List<Widget> _buildShuffledOptions() {
    final options = _shuffledOptions[_currentIndex];
    return List.generate(options.length, (index) {
      return Padding(
        padding: EdgeInsets.only(bottom: index < options.length - 1 ? 16 : 0),
        child: _buildOption(options[index], index),
      );
    });
  }

  Widget _buildOption(_OptionEntry entry, int index) {
    bool isSelected = _selectedOption == entry.letter;
    bool wasWrong = _isCorrect != null && isSelected && !_isCorrect!;
    bool wasRight = _isCorrect != null && isSelected && _isCorrect!;
    
    Color borderColor = Colors.white.withValues(alpha: 0.05);
    Color bgColor = Colors.white.withValues(alpha: 0.03);

    if (wasWrong) {
      borderColor = AppTheme.errorRed;
      bgColor = AppTheme.errorRed.withValues(alpha: 0.1);
    } else if (wasRight) {
      borderColor = AppTheme.successGreen;
      bgColor = AppTheme.successGreen.withValues(alpha: 0.1);
    } else if (isSelected) {
      borderColor = AppTheme.accentGold;
      bgColor = AppTheme.accentGold.withValues(alpha: 0.05);
    }

    return GestureDetector(
      onTap: () => _checkAnswer(entry.letter),
      child: AnimatedContainer(
        duration: 300.ms,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: isSelected ? [BoxShadow(color: borderColor.withValues(alpha: 0.1), blurRadius: 10)] : null,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? borderColor.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                border: Border.all(color: isSelected ? Colors.transparent : Colors.white10),
              ),
              child: Center(
                child: Text(entry.letter, style: TextStyle(color: isSelected ? Colors.white : Colors.white38, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(entry.text, style: Theme.of(context).textTheme.bodyLarge),
            ),
            if (wasWrong)
              const Icon(Remix.close_circle_fill, color: AppTheme.errorRed, size: 24).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
            if (wasRight)
              const Icon(Remix.checkbox_circle_fill, color: AppTheme.successGreen, size: 24).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
          ],
        ),
      ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0),
    );
  }

  Widget _buildExplanationCard(QuizModel current) {
    return GlassCard(
      borderColor: _isCorrect! ? AppTheme.successGreen.withValues(alpha: 0.3) : AppTheme.errorRed.withValues(alpha: 0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _isCorrect! ? Remix.checkbox_circle_fill : Remix.close_circle_fill, 
                color: _isCorrect! ? AppTheme.successGreen : AppTheme.errorRed,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                _isCorrect! ? '✅ صحيح! أحسنت' : '❌ خطأ. الإجابة الصحيحة هي: ${_correctAnswerText(current)}', 
                style: TextStyle(fontWeight: FontWeight.bold, color: _isCorrect! ? AppTheme.successGreen : AppTheme.errorRed, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(current.explanation, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),
        ],
      ),
    );
  }

  String _correctAnswerText(QuizModel quiz) {
    switch (quiz.correctOption) {
      case 'A': return quiz.optionA;
      case 'B': return quiz.optionB;
      case 'C': return quiz.optionC;
      case 'D': return quiz.optionD;
      default: return '';
    }
  }

  Widget _buildNextButton() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: SizedBox(
        width: double.infinity,
        height: 52, // Mission 4
        child: ElevatedButton(
          onPressed: _nextQuestion,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentGold,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Mission 4
            elevation: 8,
            shadowColor: AppTheme.accentGold.withValues(alpha: 0.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_currentIndex < _quizzes.length - 1 ? "السؤال التالي" : "عرض النتيجة النهائية", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(width: 12),
              const Icon(Remix.arrow_right_line, size: 20),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.5, end: 0);
  }
}
