import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/theme.dart';
import '../widgets/glass_card.dart';

class MemoryGamePage extends StatefulWidget {
  const MemoryGamePage({super.key});

  @override
  State<MemoryGamePage> createState() => _MemoryGamePageState();
}

class _CardModel {
  final int id;
  final int pairId;
  final IconData icon;
  bool isFaceUp = false;
  bool isMatched = false;

  _CardModel({
    required this.id,
    required this.pairId,
    required this.icon,
  });
}

class _MemoryGamePageState extends State<MemoryGamePage> {
  static const List<IconData> _icons = [
    Remix.code_line,
    Remix.bug_line,
    Remix.server_line,
    Remix.database_2_line,
    Remix.cloud_line,
    Remix.flashlight_line,
    Remix.brain_line,
    Remix.lightbulb_line,
  ];

  List<_CardModel> _cards = [];
  int _moves = 0;
  int _pairsFound = 0;
  int? _firstSelectedIndex;
  int _bestMoves = 0;
  bool _isProcessing = false;
  int _gameCounter = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _initializeCards();
    _loadBestScore();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _loadBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _bestMoves = prefs.getInt('memory_best_moves') ?? 0;
      });
    }
  }

  Future<void> _saveBestScore() async {
    if (_bestMoves == 0 || _moves < _bestMoves) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('memory_best_moves', _moves);
      if (mounted) {
        setState(() {
          _bestMoves = _moves;
        });
      }
    }
  }

  void _initializeCards() {
    final random = Random();
    final cardList = <_CardModel>[];
    for (int i = 0; i < _icons.length; i++) {
      cardList.add(_CardModel(id: i * 2, pairId: i, icon: _icons[i]));
      cardList.add(_CardModel(id: i * 2 + 1, pairId: i, icon: _icons[i]));
    }
    cardList.shuffle(random);
    setState(() {
      _cards = cardList;
      _moves = 0;
      _pairsFound = 0;
      _firstSelectedIndex = null;
      _isProcessing = false;
      _gameCounter++;
    });
  }

  void _onCardTap(int index) {
    if (_isProcessing) return;
    if (_cards[index].isFaceUp || _cards[index].isMatched) return;

    setState(() {
      _cards[index].isFaceUp = true;
    });

    if (_firstSelectedIndex == null) {
      _firstSelectedIndex = index;
    } else {
      _moves++;
      _isProcessing = true;
      final firstIndex = _firstSelectedIndex!;
      final secondIndex = index;

      if (_cards[firstIndex].pairId == _cards[secondIndex].pairId) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _cards[firstIndex].isMatched = true;
              _cards[secondIndex].isMatched = true;
              _pairsFound++;
              _isProcessing = false;
              _firstSelectedIndex = null;
              if (_pairsFound == _icons.length) {
                _saveBestScore().then((_) {
                  if (mounted) _showWinDialog();
                });
              }
            });
          }
        });
      } else {
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            setState(() {
              _cards[firstIndex].isFaceUp = false;
              _cards[secondIndex].isFaceUp = false;
              _isProcessing = false;
              _firstSelectedIndex = null;
            });
          }
        });
      }
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        title: const Text('تهانينا!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('لقد أكملت اللعبة بنجاح!', style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 16),
            Text('عدد المحاولات: $_moves', style: const TextStyle(color: AppTheme.accentGold, fontSize: 18, fontWeight: FontWeight.bold)),
            if (_bestMoves > 0)
              Text('أفضل محاولات: $_bestMoves', style: const TextStyle(color: Colors.white54, fontSize: 14)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.pop();
            },
            child: const Text('خروج', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _initializeCards();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
            child: const Text('العب مرة أخرى'),
          ),
        ],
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
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _initializeCards();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            color: AppTheme.accentGold,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildStatsRow(),
                  const SizedBox(height: 24),
                  _buildGrid(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () => context.pop(),
          ),
          Text(
            'لعبة الذاكرة البرمجية',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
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
                const Icon(Remix.check_double_line, color: AppTheme.accentGold, size: 16),
                const SizedBox(width: 6),
                Text(
                  '$_pairsFound/${_icons.length}',
                  style: const TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(Remix.shuffle_line, 'المحاولات', _moves.toString()),
          Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.1)),
          _buildStatItem(Remix.checkbox_circle_line, 'المطابقات', '$_pairsFound/${_icons.length}'),
          Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.1)),
          _buildStatItem(Remix.star_line, 'الأفضل', _bestMoves > 0 ? _bestMoves.toString() : '-'),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppTheme.accentGold, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ],
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _cards.length,
      itemBuilder: (context, index) => _CardWidget(
        key: ValueKey('${_gameCounter}_${_cards[index].id}'),
        card: _cards[index],
        onTap: () => _onCardTap(index),
      ),
    ).animate().fadeIn(delay: 400.ms);
  }
}

class _CardWidget extends StatefulWidget {
  final _CardModel card;
  final VoidCallback onTap;

  const _CardWidget({
    super.key,
    required this.card,
    required this.onTap,
  });

  @override
  State<_CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<_CardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _wasFaceUp = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _wasFaceUp = widget.card.isFaceUp;
  }

  @override
  void didUpdateWidget(_CardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.card.isFaceUp != _wasFaceUp) {
      if (widget.card.isFaceUp) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
      _wasFaceUp = widget.card.isFaceUp;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMatched = widget.card.isMatched;
    return GestureDetector(
      onTap: isMatched ? null : widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value;
          final isFront = angle < pi / 2;

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: isMatched
                  ? [
                      BoxShadow(
                        color: AppTheme.successGreen.withValues(alpha: 0.4),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Transform(
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              alignment: Alignment.center,
              child: isFront
                  ? _buildFrontSide()
                  : Transform(
                      transform: Matrix4.identity()..rotateY(pi),
                      alignment: Alignment.center,
                      child: _buildBackSide(),
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFrontSide() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: Icon(
          widget.card.icon,
          color: const Color(0xFF1E1E1E),
          size: 28,
        ),
      ),
    );
  }

  Widget _buildBackSide() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: AppTheme.accentGold,
        border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.6)),
      ),
      child: const Center(
        child: Text(
          '?',
          style: TextStyle(
            color: Colors.black,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
