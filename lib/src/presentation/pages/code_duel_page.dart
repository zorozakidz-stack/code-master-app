import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../../data/datasources/local/database_helper.dart';

class CodeDuelPage extends StatefulWidget {
  final String language;
  const CodeDuelPage({super.key, this.language = 'Python'});

  @override
  State<CodeDuelPage> createState() => _CodeDuelPageState();
}

class _CodeDuelPageState extends State<CodeDuelPage> {
  final TextEditingController _controller = TextEditingController();
  Map<String, dynamic>? _currentQuestion;
  bool _isLoading = true;
  int _score = 0;
  int _timeLeft = 30;
  bool _isGameOver = false;
  int _bestScore = 0;
  int _questionsAnswered = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadProgress();
    _loadRandomQuestion();
    _startTimer();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _saveProgress();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _bestScore = prefs.getInt('duel_best_score') ?? 0);
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    if (_score > _bestScore) {
      await prefs.setInt('duel_best_score', _score);
    }
    final db = await DatabaseHelper.instance.database;
    if (db != null) {
      final existing = await db.query('game_progress',
        where: 'game_type = ?', whereArgs: ['duel']);
      if (existing.isNotEmpty) {
        await db.update('game_progress',
          {'score': _score, 'stars': _questionsAnswered ~/ 3, 'updated_at': DateTime.now().toIso8601String()},
          where: 'game_type = ?', whereArgs: ['duel']);
      } else {
        await db.insert('game_progress', {
          'id': 'duel_progress',
          'game_type': 'duel',
          'level': 1,
          'score': _score,
          'stars': _questionsAnswered ~/ 3,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    }
  }

  void _startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _timeLeft > 0 && !_isGameOver) {
        setState(() => _timeLeft--);
        _startTimer();
      } else if (_timeLeft == 0) {
        setState(() => _isGameOver = true);
        _saveProgress();
        _showGameOverDialog();
      }
    });
  }

  Future<void> _loadRandomQuestion() async {
    setState(() => _isLoading = true);
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> questions = await db!.query(
      'game_questions',
      where: 'game_type = ? AND language = ?',
      whereArgs: ['duel', widget.language],
    );

    if (mounted) {
      if (questions.isNotEmpty) {
        final random = Random();
        setState(() {
          _currentQuestion = questions[random.nextInt(questions.length)];
          _isLoading = false;
          _controller.clear();
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  void _verifyAnswer() {
    if (_currentQuestion == null) return;

    final userAnswer = _controller.text.trim();
    final correctAnswer = _currentQuestion!['correct_answer'].toString().trim();

    if (userAnswer == correctAnswer) {
      final points = _currentQuestion!['points'] as int;
      setState(() {
        _score += points;
        _timeLeft += 5;
        _questionsAnswered++;
      });
      _showSuccessDialog(points);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('إجابة خاطئة! حاول مرة أخرى.', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  void _showSuccessDialog(int points) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Remix.fire_fill, color: AppTheme.accentGold, size: 64)
                .animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),
            Text('أحسنت! 🎉', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24)),
            const SizedBox(height: 12),
            Text('تصحيح دقيق. لقد حصلت على $points نقطة خبرة.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _loadRandomQuestion();
                },
                child: const Text('سؤال جديد'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGameOverDialog() {
    final stars = _questionsAnswered ~/ 3;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Remix.timer_flash_fill, color: AppTheme.errorRed, size: 64)
                .animate().shake(duration: 600.ms),
            const SizedBox(height: 24),
            Text('انتهى الوقت!', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24, color: AppTheme.errorRed)),
            const SizedBox(height: 12),
            Text('لقد جمعت $_score نقطة في هذه الجولة.', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Icon(
                i < stars ? Remix.star_fill : Remix.star_line,
                color: AppTheme.accentGold, size: 32,
              )),
            ),
            const SizedBox(height: 8),
            Text('أفضل نتيجة: $_bestScore', style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _saveProgress();
                      context.pop();
                    },
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
                    child: const Text('خروج'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() {
                        _timeLeft = 30;
                        _score = 0;
                        _isGameOver = false;
                        _questionsAnswered = 0;
                      });
                      _loadRandomQuestion();
                      _startTimer();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen, minimumSize: const Size(0, 52)),
                    child: const Text('إعادة'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onRefresh() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        title: const Text('إعادة تشغيل اللعبة', style: TextStyle(color: Colors.white)),
        content: const Text('سيتم إعادة تشغيل اللعبة من البداية. هل أنت متأكد؟', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      setState(() {
        _timeLeft = 30;
        _score = 0;
        _isGameOver = false;
        _questionsAnswered = 0;
      });
      await _loadRandomQuestion();
      _startTimer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.accentGold)));
    }

    if (_currentQuestion == null) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Remix.search_eye_line, size: 64, color: Colors.white10),
                  const SizedBox(height: 16),
                  const Text('لا توجد أسئلة متاحة حالياً لهذه اللغة', style: TextStyle(color: Colors.white24)),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: () => context.pop(), child: const Text('رجوع')),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            color: AppTheme.accentGold,
            child: Column(
              children: [
                _buildAppBar(context),
                _buildDuelHeader(context)
                    .animate().fadeIn(duration: 800.ms).slideY(begin: -0.1, end: 0),
                Expanded(
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    children: [
                      _buildCodeArea(context, _currentQuestion!)
                          .animate().fadeIn(delay: 200.ms),
                      const SizedBox(height: 32),
                      _buildInputField(context)
                          .animate().fadeIn(delay: 400.ms),
                      const SizedBox(height: 32),
                      _buildControls(context)
                          .animate().fadeIn(delay: 600.ms),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () {
              _saveProgress();
              context.pop();
            },
          ),
          Text('مبارزة الأكواد: ${widget.language}', style: Theme.of(context).textTheme.titleLarge),
          Row(
            children: [
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Text('XP: $_score', style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDuelHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildPlayerAvatar(context, 'أنت', true),
          Column(
            children: [
              const Text('VS', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.errorRed, fontStyle: FontStyle.italic)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: _timeLeft < 10 ? AppTheme.errorRed.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _timeLeft < 10 ? AppTheme.errorRed : AppTheme.accentGold, width: 2),
                ),
                child: Row(
                  children: [
                    Icon(Remix.timer_line, size: 16, color: _timeLeft < 10 ? AppTheme.errorRed : AppTheme.accentGold),
                    const SizedBox(width: 8),
                    Text(
                      '00:${_timeLeft.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _timeLeft < 10 ? AppTheme.errorRed : AppTheme.accentGold,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _buildPlayerAvatar(context, 'الذكاء الاصطناعي', false),
        ],
      ),
    );
  }

  Widget _buildPlayerAvatar(BuildContext context, String name, bool isSelf) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: isSelf ? AppTheme.successGreen : AppTheme.errorRed, width: 2),
          ),
          child: CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withValues(alpha: 0.05),
            child: Icon(isSelf ? Remix.user_3_line : Remix.robot_line, color: Colors.white24, size: 32),
          ),
        ),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildCodeArea(BuildContext context, Map<String, dynamic> question) {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Remix.bug_2_fill, color: AppTheme.errorRed, size: 24),
              const SizedBox(width: 12),
              Expanded(child: Text(question['title'], style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.accentGold))),
            ],
          ),
          const SizedBox(height: 16),
          Text(question['description'] ?? '', style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.5)),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Text(
              question['code'] ?? '',
              style: const TextStyle(fontFamily: 'monospace', color: Colors.orangeAccent, fontSize: 16, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.2)),
      ),
      child: TextField(
        controller: _controller,
        style: const TextStyle(fontFamily: 'monospace', color: AppTheme.successGreen, fontSize: 18),
        decoration: const InputDecoration(
          hintText: 'اكتب الكود الصحيح هنا...',
          hintStyle: TextStyle(color: Colors.white24, fontSize: 14),
          border: InputBorder.none,
          prefixIcon: Icon(Remix.terminal_box_fill, color: AppTheme.successGreen),
          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildControls(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _verifyAnswer,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.successGreen,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Remix.send_plane_2_fill, size: 20),
                  SizedBox(width: 12),
                  Text('تأكيد التصحيح', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        InkWell(
          onTap: _loadRandomQuestion,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: const Icon(Remix.refresh_line, color: AppTheme.accentGold),
          ),
        ),
      ],
    );
  }
}
