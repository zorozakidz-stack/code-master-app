import 'dart:math';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../../data/models/quiz_question.dart';
import '../../services/adaptive_quiz_service.dart';

class AdaptiveQuizScreen extends StatefulWidget {
  final String courseId;
  final String courseName;

  const AdaptiveQuizScreen({
    super.key,
    required this.courseId,
    required this.courseName,
  });

  @override
  State<AdaptiveQuizScreen> createState() => _AdaptiveQuizScreenState();
}

class _AdaptiveQuizScreenState extends State<AdaptiveQuizScreen> with TickerProviderStateMixin {
  final AdaptiveQuizService _service = AdaptiveQuizService.instance;

  List<QuizQuestion> _allQuestions = [];
  List<QuizQuestion> _remainingEasy = [];
  List<QuizQuestion> _remainingMedium = [];
  List<QuizQuestion> _remainingHard = [];

  QuizQuestion? _currentQuestion;
  int _currentDifficulty = 1;
  int _correctCount = 0;
  int _answeredCount = 0;
  int? _selectedIndex;
  bool _isAnswered = false;
  bool _isLoading = true;
  bool _isFinished = false;
  bool _passed = false;
  int _totalQuestions = 10;
  int _questionIndex = 0;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(duration: const Duration(milliseconds: 300), vsync: this);
    _slideAnimation = Tween<Offset>(begin: const Offset(0.5, 0), end: Offset.zero).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
    _loadQuestions();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    final all = await _service.getQuestions(widget.courseId);
    setState(() {
      _allQuestions = all;
      _remainingEasy = all.where((q) => q.difficulty == 1).toList()..shuffle();
      _remainingMedium = all.where((q) => q.difficulty == 2).toList()..shuffle();
      _remainingHard = all.where((q) => q.difficulty == 3).toList()..shuffle();
      _isLoading = false;
    });
    _pickNextQuestion();
  }

  void _pickNextQuestion() {
    final rng = Random();
    List<QuizQuestion> pool;

    switch (_currentDifficulty) {
      case 1:
        pool = _remainingEasy;
        break;
      case 2:
        pool = _remainingMedium;
        break;
      default:
        pool = _remainingHard;
        break;
    }

    if (pool.isEmpty) {
      final fallbacks = [
        ..._remainingEasy,
        ..._remainingMedium,
        ..._remainingHard,
      ]..shuffle();
      if (fallbacks.isEmpty) {
        setState(() => _isFinished = true);
        return;
      }
      pool = fallbacks;
    }

    final picked = pool.removeAt(rng.nextInt(pool.length));
    setState(() {
      _currentQuestion = picked;
      _selectedIndex = null;
      _isAnswered = false;
    });
    _slideController.reset();
    _slideController.forward();
  }

  void _selectAnswer(int index) {
    if (_isAnswered || _currentQuestion == null) return;

    setState(() {
      _selectedIndex = index;
      _isAnswered = true;
      _answeredCount++;
      if (index == _currentQuestion!.correctIndex) {
        _correctCount++;
      }
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted || _isFinished) return;
      _questionIndex++;
      if (_questionIndex >= _totalQuestions) {
        _finishQuiz();
      } else {
        _adaptDifficulty();
        _pickNextQuestion();
      }
    });
  }

  void _adaptDifficulty() {
    if (_answeredCount == 0) return;
    final percentage = _correctCount / _answeredCount;
    if (percentage >= 0.7) {
      _currentDifficulty = (_currentDifficulty + 1).clamp(1, 3);
    } else {
      _currentDifficulty = (_currentDifficulty - 1).clamp(1, 3);
    }
  }

  void _finishQuiz() {
    final percentage = _answeredCount > 0 ? _correctCount / _answeredCount : 0.0;
    _passed = percentage >= 0.6;
    _service.saveQuizResult(widget.courseId, _correctCount, _answeredCount, _passed);
    setState(() => _isFinished = true);
  }

  String _difficultyLabel(int d) {
    switch (d) {
      case 1: return 'سهل';
      case 2: return 'متوسط';
      case 3: return 'صعب';
      default: return '';
    }
  }

  Color _difficultyColor(int d) {
    switch (d) {
      case 1: return AppTheme.successGreen;
      case 2: return AppTheme.accentGold;
      case 3: return AppTheme.errorRed;
      default: return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Remix.arrow_right_line, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('اختبار ${widget.courseName}', style: const TextStyle(color: Colors.white, fontSize: 16)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentGold))
          : _allQuestions.isEmpty
              ? _buildEmptyState()
              : _isFinished
                  ? _buildResultScreen()
                  : _buildQuizContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Remix.questionnaire_line, color: Colors.white24, size: 64),
          const SizedBox(height: 16),
          const Text('لا توجد أسئلة لهذه الدورة', style: TextStyle(color: Colors.white38, fontSize: 16)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Remix.arrow_right_line),
            label: const Text('العودة'),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizContent() {
    final q = _currentQuestion;
    if (q == null) return const SizedBox();

    final progress = _questionIndex / _totalQuestions;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('سؤال ${_questionIndex + 1} / $_totalQuestions', style: const TextStyle(color: Colors.white54, fontSize: 13)),
                  Row(
                    children: [
                      Text('الصعوبة: ', style: const TextStyle(color: Colors.white38, fontSize: 13)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _difficultyColor(_currentDifficulty).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _difficultyLabel(_currentDifficulty),
                          style: TextStyle(color: _difficultyColor(_currentDifficulty), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.white10,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentGold),
                  minHeight: 4,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Row(
            children: [
              Icon(Remix.checkbox_circle_line, color: AppTheme.successGreen, size: 16),
              const SizedBox(width: 4),
              Text('$_correctCount / $_answeredCount', style: const TextStyle(color: Colors.white54, fontSize: 13)),
            ],
          ),
        ),
        Expanded(
          child: SlideTransition(
            position: _slideAnimation,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildQuestionCard(q),
                  const SizedBox(height: 20),
                  ...List.generate(q.options.length, (i) => _buildOption(q, i)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(QuizQuestion q) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A237E), Color(0xFF283593)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.1), blurRadius: 12)],
      ),
      child: Text(
        q.question,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600, height: 1.5),
      ),
    );
  }

  Widget _buildOption(QuizQuestion q, int i) {
    final isCorrect = i == q.correctIndex;
    final isSelected = i == _selectedIndex;
    Color bgColor;
    Color textColor;
    IconData? icon;

    if (!_isAnswered) {
      bgColor = Colors.white.withValues(alpha: 0.06);
      textColor = Colors.white;
      icon = null;
    } else if (isCorrect) {
      bgColor = AppTheme.successGreen.withValues(alpha: 0.2);
      textColor = AppTheme.successGreen;
      icon = Remix.checkbox_circle_fill;
    } else if (isSelected && !isCorrect) {
      bgColor = AppTheme.errorRed.withValues(alpha: 0.2);
      textColor = AppTheme.errorRed;
      icon = Remix.close_circle_fill;
    } else {
      bgColor = Colors.white.withValues(alpha: 0.06);
      textColor = Colors.white38;
      icon = null;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => _selectAnswer(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? (isCorrect ? AppTheme.successGreen : AppTheme.errorRed)
                  : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? Colors.transparent : Colors.white.withValues(alpha: 0.08),
                  border: Border.all(color: textColor.withValues(alpha: 0.3)),
                ),
                child: Center(
                  child: icon != null
                      ? Icon(icon, color: textColor, size: 18)
                      : Text(
                          String.fromCharCode(65 + i),
                          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  q.options[i],
                  style: TextStyle(color: textColor, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    final percentage = _answeredCount > 0 ? _correctCount / _answeredCount : 0.0;
    final icon = _passed ? Remix.award_fill : Remix.emotion_sad_line;
    final iconColor = _passed ? AppTheme.accentGold : Colors.white38;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 80),
            const SizedBox(height: 24),
            Text(
              _passed ? 'تهانينا! 🎉' : 'حاول مرة أخرى',
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  Text(
                    '${(percentage * 100).toInt()}%',
                    style: const TextStyle(color: AppTheme.accentGold, fontSize: 48, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_correctCount من $_answeredCount إجابات صحيحة',
                    style: const TextStyle(color: Colors.white54, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isFinished = false;
                      _questionIndex = 0;
                      _correctCount = 0;
                      _answeredCount = 0;
                      _currentDifficulty = 1;
                      _remainingEasy = _allQuestions.where((q) => q.difficulty == 1).toList()..shuffle();
                      _remainingMedium = _allQuestions.where((q) => q.difficulty == 2).toList()..shuffle();
                      _remainingHard = _allQuestions.where((q) => q.difficulty == 3).toList()..shuffle();
                    });
                    _pickNextQuestion();
                  },
                  icon: const Icon(Remix.refresh_line),
                  label: const Text('إعادة الاختبار'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Remix.arrow_right_line),
                  label: const Text('العودة'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
