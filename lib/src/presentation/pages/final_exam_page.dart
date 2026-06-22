import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/repositories/user_repository.dart';
import '../widgets/glass_card.dart';

class FinalExamPage extends StatefulWidget {
  final String courseId;
  final String courseName;

  const FinalExamPage({super.key, required this.courseId, required this.courseName});

  @override
  State<FinalExamPage> createState() => _FinalExamPageState();
}

class _ExamQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  _ExamQuestion({required this.question, required this.options, required this.correctIndex, required this.explanation});
}

class _FinalExamPageState extends State<FinalExamPage> {
  List<_ExamQuestion> _questions = [];
  final Map<int, int> _answers = {};
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _submitted = false;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final filePath = 'assets/data/curriculum/${widget.courseId}_course.json';
      final jsonString = await rootBundle.loadString(filePath);
      final data = jsonDecode(jsonString);
      final lessons = data['lessons'] as List<dynamic>? ?? [];

      final allQuestions = <_ExamQuestion>[];
      for (final lesson in lessons) {
        final quiz = lesson['quiz'];
        if (quiz != null) {
          final options = List<String>.from(quiz['options'] ?? []);
          if (options.length >= 4) {
            allQuestions.add(_ExamQuestion(
              question: quiz['question'] ?? '',
              options: options,
              correctIndex: quiz['correct'] ?? 0,
              explanation: quiz['explanation'] ?? '',
            ));
          }
        }
      }

      allQuestions.shuffle(_random);
      final selected = allQuestions.take(min(20, allQuestions.length)).toList();

      setState(() {
        _questions = selected;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _submitExam() {
    int correctCount = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctIndex) {
        correctCount++;
      }
    }

    final total = _questions.length;
    final score = (correctCount / total) * 100;
    final passed = score >= 80;

    setState(() => _submitted = true);

    _saveAndShowResult(correctCount, total, passed);
  }

  Future<void> _saveAndShowResult(int correct, int total, bool passed) async {
    if (passed) {
      await sl<UserRepository>().addXP(200);
      await sl<UserRepository>().addCoins(100);

      final db = await DatabaseHelper.instance.database;
      if (db != null) {
        await db.insert('certificates', {
          'id': const Uuid().v4(),
          'course_id': widget.courseId,
          'course_name': widget.courseName,
          'score': correct,
          'total': total,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                passed ? Remix.award_fill : Remix.close_circle_fill,
                color: passed ? AppTheme.accentGold : AppTheme.errorRed,
                size: 80,
              ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
              const SizedBox(height: 24),
              Text(
                passed ? 'مبروك! لقد نجحت في الاختبار النهائي!' : 'للأسف، لم تنجح هذه المرة',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'النتيجة: $correct / $total (${(correct / total * 100).toStringAsFixed(1)}%)',
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
              if (!passed) ...[
                const SizedBox(height: 8),
                Text(
                  'نسبة النجاح: 80%',
                  style: TextStyle(color: AppTheme.accentGold.withValues(alpha: 0.7), fontSize: 14),
                ),
              ],
              if (passed) ...[
                const SizedBox(height: 8),
                const Text(
                  '+200 XP  +100 عملات',
                  style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                const Icon(Remix.verified_badge_fill, color: AppTheme.accentGold, size: 40),
                const SizedBox(height: 4),
                Text(
                  'شهادة إتمام ✅',
                  style: TextStyle(color: AppTheme.accentGold.withValues(alpha: 0.8), fontSize: 14),
                ),
              ],
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.pop();
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white10),
                      child: const Text('إغلاق'),
                    ),
                  ),
                  if (!passed) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() {
                            _currentIndex = 0;
                            _answers.clear();
                            _submitted = false;
                            _loadQuestions();
                          });
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.accentGold)));
    }

    if (_questions.isEmpty) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Remix.error_warning_line, size: 64, color: AppTheme.accentGold),
                const SizedBox(height: 16),
                const Text('لا توجد أسئلة متاحة لهذه الدورة', style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: () => context.pop(), child: const Text('العودة')),
              ],
            ),
          ),
        ),
      );
    }

    final q = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentGold),
                minHeight: 6,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'السؤال ${_currentIndex + 1} من ${_questions.length}',
                        style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      GlassCard(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          q.question,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, height: 1.5),
                        ),
                      ).animate().fadeIn().slideX(begin: 0.1, end: 0),
                      const SizedBox(height: 32),
                      ...List.generate(q.options.length, (i) {
                        if (q.options[i].isEmpty) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildOption(i, q.options[i], q.correctIndex),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: _submitted ? null : () => context.pop(),
            icon: const Icon(Remix.close_line, color: Colors.white),
          ),
          Expanded(
            child: Text(
              'الاختبار النهائي - ${widget.courseName}',
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${_answers.length}/${_questions.length}',
            style: const TextStyle(color: AppTheme.accentGold, fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(int index, String text, int correctIndex) {
    final isSelected = _answers[_currentIndex] == index;
    Color borderColor = Colors.white10;
    Color bgColor = Colors.white.withValues(alpha: 0.03);

    if (_submitted) {
      if (index == correctIndex) {
        borderColor = AppTheme.successGreen;
        bgColor = AppTheme.successGreen.withValues(alpha: 0.1);
      } else if (isSelected) {
        borderColor = AppTheme.errorRed;
        bgColor = AppTheme.errorRed.withValues(alpha: 0.1);
      }
    } else if (isSelected) {
      borderColor = AppTheme.accentGold;
      bgColor = AppTheme.accentGold.withValues(alpha: 0.05);
    }

    return GestureDetector(
      onTap: _submitted ? null : () => setState(() => _answers[_currentIndex] = index),
      child: AnimatedContainer(
        duration: 300.ms,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor, width: 2),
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
                child: Text('ABCD'[index], style: TextStyle(color: isSelected ? Colors.white : Colors.white38, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
            ),
            if (_submitted && index == correctIndex)
              const Icon(Remix.checkbox_circle_fill, color: AppTheme.successGreen, size: 24).animate().scale(duration: 300.ms),
            if (_submitted && isSelected && index != correctIndex)
              const Icon(Remix.close_circle_fill, color: AppTheme.errorRed, size: 24).animate().scale(duration: 300.ms),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildFooter() {
    final isLast = _currentIndex == _questions.length - 1;
    final hasAnswer = _answers.containsKey(_currentIndex);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark.withValues(alpha: 0.5),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentIndex > 0)
            TextButton.icon(
              onPressed: () => setState(() => _currentIndex--),
              icon: const Icon(Remix.arrow_right_s_line),
              label: const Text('السابق'),
              style: TextButton.styleFrom(foregroundColor: Colors.white54),
            )
          else
            const SizedBox(width: 80),
          ElevatedButton(
            onPressed: hasAnswer
                ? (isLast
                    ? _submitExam
                    : () => setState(() => _currentIndex++))
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: isLast ? AppTheme.accentGold : Colors.white,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(isLast ? 'إنهاء الاختبار' : 'التالي', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}