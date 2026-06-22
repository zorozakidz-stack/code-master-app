import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../data/models/phase_quiz_model.dart';
import '../../data/datasources/local/database_helper.dart';
import '../widgets/glass_card.dart';
import 'dart:async';

class PhaseQuizPage extends StatefulWidget {
  final String quizId;

  const PhaseQuizPage({super.key, required this.quizId});

  @override
  State<PhaseQuizPage> createState() => _PhaseQuizPageState();
}

class _PhaseQuizPageState extends State<PhaseQuizPage> {
  PhaseQuizModel? _quiz;
  List<PhaseQuizQuestionModel> _questions = [];
  bool _isLoading = true;
  int _currentIndex = 0;
  final Map<int, String> _answers = {};
  Timer? _timer;
  int _timeLeft = 15 * 60; // 15 minutes

  @override
  void initState() {
    super.initState();
    _loadQuiz();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _timer?.cancel();
        _submitQuiz();
      }
    });
  }

  Future<void> _loadQuiz() async {
    final db = await DatabaseHelper.instance.database;
    if (db == null) return;

    final quizMaps = await db.query('phase_quizzes', where: 'id = ?', whereArgs: [widget.quizId]);
    final questionMaps = await db.query('phase_quiz_questions', where: 'quiz_id = ?', whereArgs: [widget.quizId], orderBy: 'order_number');

    if (quizMaps.isNotEmpty) {
      setState(() {
        _quiz = PhaseQuizModel.fromMap(quizMaps.first);
        _questions = questionMaps.map((m) => PhaseQuizQuestionModel.fromMap(m)).toList();
        _isLoading = false;
      });
    }
  }

  void _submitQuiz() {
    _timer?.cancel();
    int correctCount = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_answers[i] == _questions[i].correctOption) {
        correctCount++;
      }
    }

    final double score = (correctCount / _questions.length) * 100;
    final bool passed = score >= (_quiz?.requiredScore ?? 70.0);

    _saveResult(score, passed);
    _showResultDialog(correctCount, score, passed);
  }

  Future<void> _saveResult(double score, bool passed) async {
    final db = await DatabaseHelper.instance.database;
    if (db == null || _quiz == null) return;

    await db.update(
      'phase_quizzes',
      {
        'is_completed': passed ? 1 : (_quiz!.isCompleted ? 1 : 0),
        'best_score': score > _quiz!.bestScore ? score : _quiz!.bestScore,
        'attempts': _quiz!.attempts + 1,
      },
      where: 'id = ?',
      whereArgs: [_quiz!.id],
    );

    if (passed) {
      // Reward XP to user
      await db.rawUpdate('UPDATE users SET xp = xp + ? WHERE id = ?', [_quiz!.xpReward, '1']);
    }
  }

  void _showResultDialog(int correct, double score, bool passed) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                passed ? Remix.checkbox_circle_fill : Remix.error_warning_fill,
                color: passed ? AppTheme.successGreen : AppTheme.errorRed,
                size: 80,
              ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
              const SizedBox(height: 24),
              Text(
                passed ? 'مبروك! لقد نجحت' : 'للأسف، لم تنجح هذه المرة',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                'النتيجة: $correct / ${_questions.length} (${score.toStringAsFixed(1)}%)',
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
              if (passed) ...[
                const SizedBox(height: 8),
                Text(
                  '+${_quiz?.xpReward} XP',
                  style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 20),
                ),
              ],
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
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
                          Navigator.pop(context);
                          setState(() {
                            _currentIndex = 0;
                            _answers.clear();
                            _timeLeft = 15 * 60;
                            _startTimer();
                          });
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                        child: const Text('إعادة'),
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
                      _buildOption('A', q.optionA),
                      _buildOption('B', q.optionB),
                      _buildOption('C', q.optionC),
                      _buildOption('D', q.optionD),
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
    final minutes = (_timeLeft / 60).floor();
    final seconds = _timeLeft % 60;
    final timeStr = '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Remix.close_line, color: Colors.white),
          ),
          Expanded(
            child: Text(
              _quiz?.title ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _timeLeft < 60 ? AppTheme.errorRed.withValues(alpha: 0.2) : Colors.white10,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _timeLeft < 60 ? AppTheme.errorRed : Colors.white24),
            ),
            child: Row(
              children: [
                Icon(Remix.timer_line, size: 16, color: _timeLeft < 60 ? AppTheme.errorRed : AppTheme.accentGold),
                const SizedBox(width: 8),
                Text(timeStr, style: TextStyle(color: _timeLeft < 60 ? AppTheme.errorRed : Colors.white, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(String code, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    bool isSelected = _answers[_currentIndex] == code;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassCard(
        onTap: () => setState(() => _answers[_currentIndex] = code),
        padding: const EdgeInsets.all(16),
        borderColor: isSelected ? AppTheme.accentGold : Colors.white10,
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.accentGold : Colors.white10,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  code,
                  style: TextStyle(color: isSelected ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    ).animate(target: isSelected ? 1 : 0).scale(duration: 200.ms, begin: const Offset(1, 1), end: const Offset(1.02, 1.02));
  }

  Widget _buildFooter() {
    bool isLast = _currentIndex == _questions.length - 1;
    bool hasAnswer = _answers.containsKey(_currentIndex);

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
            onPressed: hasAnswer ? (isLast ? _submitQuiz : () => setState(() => _currentIndex++)) : null,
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
