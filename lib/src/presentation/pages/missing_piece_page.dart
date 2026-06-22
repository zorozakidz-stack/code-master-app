import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter/services.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../../data/datasources/local/database_helper.dart';

class MissingPiecePage extends StatefulWidget {
  final String language;
  const MissingPiecePage({super.key, this.language = 'Python'});

  @override
  State<MissingPiecePage> createState() => _MissingPiecePageState();
}

class _MissingPiecePageState extends State<MissingPiecePage> {
  Map<String, dynamic>? _currentQuestion;
  bool _isLoading = true;
  String? _selectedOption;
  bool _showResult = false;
  int _score = 0;
  int _correctCount = 0;
  // ignore: unused_field
  int _bestScore = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _loadRandomQuestion();
    _loadProgress();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final db = await DatabaseHelper.instance.database;
    if (db != null) {
      final existing = await db.query('game_progress',
        where: 'game_type = ?', whereArgs: ['missing_piece']);
      if (existing.isNotEmpty) {
        setState(() {
          _bestScore = existing.first['score'] as int? ?? 0;
        });
      }
    }
  }

  Future<void> _saveProgress() async {
    final db = await DatabaseHelper.instance.database;
    if (db != null) {
      final existing = await db.query('game_progress',
        where: 'game_type = ?', whereArgs: ['missing_piece']);
      if (existing.isNotEmpty) {
        if (_score > (existing.first['score'] as int? ?? 0)) {
          await db.update('game_progress',
            {'score': _score, 'stars': _correctCount ~/ 2, 'updated_at': DateTime.now().toIso8601String()},
            where: 'game_type = ?', whereArgs: ['missing_piece']);
        }
      } else {
        await db.insert('game_progress', {
          'id': 'missing_piece_progress',
          'game_type': 'missing_piece',
          'level': 1,
          'score': _score,
          'stars': _correctCount ~/ 2,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    }
  }

  Future<void> _loadRandomQuestion() async {
    setState(() {
      _isLoading = true;
      _selectedOption = null;
      _showResult = false;
    });

    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> questions = await db!.query(
      'game_questions',
      where: 'game_type = ? AND language = ?',
      whereArgs: ['missing_piece', widget.language],
    );

    if (mounted) {
      if (questions.isNotEmpty) {
        final random = Random();
        setState(() {
          _currentQuestion = questions[random.nextInt(questions.length)];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleOptionTap(String option) {
    if (_showResult) return;

    setState(() {
      _selectedOption = option;
      _showResult = true;
    });

    if (option == _currentQuestion!['correct_answer']) {
      setState(() {
        _score += _currentQuestion!['points'] as int;
        _correctCount++;
      });
      _saveProgress();
    }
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
        _score = 0;
        _correctCount = 0;
      });
      await _loadRandomQuestion();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_currentQuestion == null) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
          child: SafeArea(child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('لا توجد أسئلة متاحة حالياً لهذه اللغة', style: TextStyle(color: Colors.white54)),
                const SizedBox(height: 24),
                ElevatedButton(onPressed: () => context.pop(), child: const Text('رجوع')),
              ],
            ),
          )),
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
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              children: [
                _buildAppBar(context),
                const SizedBox(height: 16),
                _buildChallengeBox(_currentQuestion!),
                const SizedBox(height: 30),
                _buildOptionsGrid(_currentQuestion!),
                if (_showResult) ...[
                  const SizedBox(height: 20),
                  _buildExplanationBox(_currentQuestion!),
                  const SizedBox(height: 30),
                  _buildNextButton(),
                ],
                const SizedBox(height: 50),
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
          Text('القطعة المفقودة - ${widget.language}', style: Theme.of(context).textTheme.titleLarge),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('XP: $_score', style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeBox(Map<String, dynamic> question) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Remix.puzzle_2_line, color: AppTheme.accentGold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  question['title'] ?? 'أكمل الكود',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(question['description'] ?? '', style: const TextStyle(fontSize: 13, color: Colors.white70)),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white10),
            ),
            child: Text(
              question['code'] ?? '',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 18, color: Colors.blueAccent, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildOptionsGrid(Map<String, dynamic> question) {
    final List<String> options = (question['options'] as String).split('|');
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 2.2,
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        final option = options[index];
        bool isSelected = _selectedOption == option;
        bool isCorrect = option == question['correct_answer'];

        Color cardColor = Colors.white.withValues(alpha: 0.05);
        if (_showResult) {
          if (isCorrect) cardColor = AppTheme.successGreen.withValues(alpha: 0.3);
          else if (isSelected) cardColor = AppTheme.errorRed.withValues(alpha: 0.3);
        }

        return GlassCard(
          onTap: () => _handleOptionTap(option),
          borderColor: isSelected ? AppTheme.accentGold : null,
          child: Container(
            color: cardColor,
            child: Center(
              child: Text(
                option,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isSelected ? AppTheme.accentGold : Colors.white,
                ),
              ),
            ),
          ),
        ).animate(target: isSelected ? 1 : 0).shimmer(duration: 1.seconds);
      },
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildExplanationBox(Map<String, dynamic> question) {
    bool wasCorrect = _selectedOption == question['correct_answer'];
    return GlassCard(
      padding: const EdgeInsets.all(15),
      borderColor: wasCorrect ? AppTheme.successGreen : AppTheme.errorRed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                wasCorrect ? Remix.checkbox_circle_line : Remix.error_warning_line,
                color: wasCorrect ? AppTheme.successGreen : AppTheme.errorRed,
              ),
              const SizedBox(width: 10),
              Text(
                wasCorrect ? 'إجابة رائعة!' : 'لا بأس، تعلم من خطئك',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: wasCorrect ? AppTheme.successGreen : AppTheme.errorRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            question['explanation'] ?? '',
            style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
          ),
        ],
      ),
    ).animate().slideY(begin: 0.2).fadeIn();
  }

  Widget _buildNextButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _loadRandomQuestion,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.accentGold,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('سؤال جديد', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(width: 10),
            Icon(Remix.arrow_right_line, color: Colors.black),
          ],
        ),
      ),
    ).animate().fadeIn();
  }
}
