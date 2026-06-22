import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';
import '../../data/datasources/local/database_helper.dart';

class CodeCastlePage extends StatefulWidget {
  const CodeCastlePage({super.key});

  @override
  State<CodeCastlePage> createState() => _CodeCastlePageState();
}

class _CodeCastlePageState extends State<CodeCastlePage> {
  int _currentLevel = 1;
  final int _totalLevels = 5;

  Map<String, dynamic>? _activeQuestion;
  final Set<int> _unlockedDoors = {1};
  int _score = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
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
        where: 'game_type = ?', whereArgs: ['castle']);
      if (existing.isNotEmpty) {
        final data = existing.first;
        setState(() {
          _currentLevel = data['level'] as int? ?? 1;
          _score = data['score'] as int? ?? 0;
          for (int i = 1; i <= _currentLevel; i++) {
            _unlockedDoors.add(i);
          }
        });
      }
    }
  }

  Future<void> _saveProgress() async {
    final db = await DatabaseHelper.instance.database;
    if (db != null) {
      final existing = await db.query('game_progress',
        where: 'game_type = ?', whereArgs: ['castle']);
      if (existing.isNotEmpty) {
        await db.update('game_progress',
          {'level': _currentLevel, 'score': _score, 'stars': _currentLevel - 1, 'updated_at': DateTime.now().toIso8601String()},
          where: 'game_type = ?', whereArgs: ['castle']);
      } else {
        await db.insert('game_progress', {
          'id': 'castle_progress',
          'game_type': 'castle',
          'level': _currentLevel,
          'score': _score,
          'stars': _currentLevel - 1,
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
    }
  }

  Future<void> _openDoor(int level) async {
    if (level > _currentLevel) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب عليك فتح الأبواب السابقة أولاً!'), backgroundColor: AppTheme.errorRed),
      );
      return;
    }

    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> questions = await db!.query(
      'game_questions',
      where: 'game_type = ?',
      whereArgs: ['missing_piece'],
    );

    if (mounted) {
      if (questions.isNotEmpty) {
        final random = Random();
        setState(() {
          _activeQuestion = questions[random.nextInt(questions.length)];
        });
        _showChallengeDialog(level);
      }
    }
  }

  void _showChallengeDialog(int level) {
    String? selectedOption;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          contentPadding: const EdgeInsets.all(32),
          title: Row(
            children: [
              const Icon(Remix.git_repository_private_fill, color: AppTheme.accentGold, size: 28),
              const SizedBox(width: 12),
              Text('تحدي الباب $level', style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_activeQuestion!['description'] ?? '', style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5)),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withValues(alpha: 0.05))),
                  child: Text(_activeQuestion!['code'] ?? '', style: const TextStyle(fontFamily: 'monospace', color: Colors.blueAccent, fontSize: 14)),
                ),
                const SizedBox(height: 24),
                ...(_activeQuestion!['options'] as String).split('|').map((opt) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(color: selectedOption == opt ? AppTheme.accentGold.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.03), borderRadius: BorderRadius.circular(12)),
                  child: RadioListTile<String>(
                    title: Text(opt, style: TextStyle(color: selectedOption == opt ? Colors.white : Colors.white60, fontSize: 14)),
                    value: opt,
                    groupValue: selectedOption,
                    activeColor: AppTheme.accentGold,
                    onChanged: (val) => setDialogState(() => selectedOption = val),
                  ),
                )),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('انسحاب', style: TextStyle(color: Colors.white30))),
            ElevatedButton(
              onPressed: () {
                if (selectedOption == _activeQuestion!['correct_answer']) {
                  Navigator.pop(context);
                  _handleSuccess(level);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الإجابة خاطئة! الباب مغلق بإحكام.'), backgroundColor: AppTheme.errorRed),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.successGreen, minimumSize: const Size(100, 48)),
              child: const Text('فتح الباب'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSuccess(int level) {
    setState(() {
      _score += 50;
      if (level == _currentLevel && _currentLevel < _totalLevels) {
        _currentLevel++;
        _unlockedDoors.add(_currentLevel);
      }
    });
    _saveProgress();

    if (level == _totalLevels) {
      _showVictoryDialog();
    } else {
      _showLevelSuccessDialog(level);
    }
  }

  void _showLevelSuccessDialog(int level) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Remix.door_open_fill, color: AppTheme.successGreen, size: 64)
                .animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),
            Text('تم فتح الباب $level!', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24)),
            const SizedBox(height: 12),
            const Text('لقد حصلت على +50 XP واقتربت أكثر من قمة القلعة.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('تابع الصعود'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showVictoryDialog() {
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
            const Icon(Remix.vip_crown_fill, size: 80, color: AppTheme.accentGold)
                .animate(onPlay: (c) => c.repeat()).shimmer(duration: 2.seconds),
            const SizedBox(height: 24),
            Text('النصر العظيم! 👑', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28, color: AppTheme.accentGold)),
            const SizedBox(height: 16),
            const Text('لقد وصلت إلى قمة القلعة وأنقذت الأميرة! أنت ملك الأكواد الحقيقي للمملكة.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5)),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.pop();
                },
                child: const Text('العودة للمملكة'),
              ),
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
        content: const Text('سيتم إعادة تعيين تقدمك بالكامل. هل أنت متأكد؟', style: TextStyle(color: Colors.white70)),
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
      final db = await DatabaseHelper.instance.database;
      if (db != null) {
        await db.delete('game_progress', where: 'game_type = ?', whereArgs: ['castle']);
      }
      setState(() {
        _currentLevel = 1;
        _score = 0;
        _unlockedDoors.clear();
        _unlockedDoors.add(1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                _buildCastleHeader(context)
                    .animate().fadeIn(duration: 800.ms).slideY(begin: -0.1, end: 0),
                Expanded(
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    itemCount: _totalLevels,
                    itemBuilder: (context, index) {
                      int level = index + 1;
                      bool isUnlocked = _unlockedDoors.contains(level);
                      bool isCompleted = level < _currentLevel;
                      return _buildLevelDoor(context, level, isUnlocked, isCompleted);
                    },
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
          Text('قلعة الأكواد السرية', style: Theme.of(context).textTheme.titleLarge),
          Container(
            margin: const EdgeInsets.only(left: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppTheme.accentGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Text('XP: $_score', style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildCastleHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.accentGold.withValues(alpha: 0.1), Colors.transparent]),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          const Icon(Remix.ancient_gate_fill, size: 80, color: AppTheme.accentGold),
          const SizedBox(height: 16),
          const Text('أنقذ الأميرة في الطابق العلوي! 🏰', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(20)),
            child: Text('أنت في الطابق $_currentLevel من $_totalLevels', style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelDoor(BuildContext context, int level, bool isUnlocked, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: GlassCard(
        onTap: isUnlocked ? () => _openDoor(level) : null,
        padding: const EdgeInsets.all(24),
        borderColor: isCompleted ? AppTheme.successGreen : (isUnlocked ? AppTheme.accentGold : Colors.white.withValues(alpha: 0.05)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCompleted ? AppTheme.successGreen.withValues(alpha: 0.1) : (isUnlocked ? AppTheme.accentGold.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.02)),
                shape: BoxShape.circle,
                border: Border.all(color: isCompleted ? AppTheme.successGreen : (isUnlocked ? AppTheme.accentGold : Colors.white10)),
              ),
              child: Text('$level', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: isUnlocked ? Colors.white : Colors.white10)),
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCompleted ? 'تم فتح الباب' : (isUnlocked ? 'الباب الحالي' : 'الباب مغلق'),
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isCompleted ? AppTheme.successGreen : (isUnlocked ? Colors.white : Colors.white10)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isCompleted ? 'لقد تجاوزت هذا التحدي بنجاح' : (isUnlocked ? 'اضغط لمواجهة حارس الباب' : 'افتح الأبواب السابقة أولاً'),
                    style: TextStyle(fontSize: 12, color: isUnlocked ? Colors.white54 : Colors.white.withValues(alpha: 0.02)),
                  ),
                ],
              ),
            ),
            Icon(
              isCompleted ? Remix.door_open_fill : (isUnlocked ? Remix.door_lock_fill : Remix.lock_password_fill),
              color: isCompleted ? AppTheme.successGreen : (isUnlocked ? AppTheme.accentGold : Colors.white.withValues(alpha: 0.02)),
              size: 32,
            ),
          ],
        ),
      ).animate(target: isUnlocked ? 1 : 0).shimmer(duration: 2.seconds, delay: (level * 100).ms),
    );
  }
}
