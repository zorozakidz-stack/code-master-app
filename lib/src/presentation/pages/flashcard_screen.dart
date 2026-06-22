import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import '../../config/theme.dart';
import '../../data/models/flashcard.dart';
import '../../services/flashcard_service.dart';

class FlashcardScreen extends StatefulWidget {
  final String courseId;
  final String courseName;

  const FlashcardScreen({
    super.key,
    required this.courseId,
    required this.courseName,
  });

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  final FlashcardService _service = FlashcardService.instance;

  List<Flashcard> _cards = [];
  Set<String> _reviewedIds = {};
  bool _isLoading = true;
  bool _showAnswer = false;

  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );
    _loadFlashcards();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _flipController.dispose();
    super.dispose();
  }

  Future<void> _loadFlashcards() async {
    _reviewedIds = await _service.getReviewedIds();
    final cards = await _service.getFlashcards(widget.courseId);
    setState(() {
      _cards = cards;
      _isLoading = false;
    });
  }

  void _flipCard() {
    if (_showAnswer) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _showAnswer = !_showAnswer);
  }

  void _nextCard() {
    if (_pageController.page! < _cards.length - 1) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
    if (_showAnswer) {
      _flipController.reverse();
      setState(() => _showAnswer = false);
    }
  }

  void _previousCard() {
    if (_pageController.page! > 0) {
      _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
    if (_showAnswer) {
      _flipController.reverse();
      setState(() => _showAnswer = false);
    }
  }

  void _shuffleCards() {
    setState(() {
      _cards.shuffle();
      _pageController.jumpToPage(0);
    });
    if (_showAnswer) {
      _flipController.reverse();
      setState(() => _showAnswer = false);
    }
  }

  Future<void> _markReviewed() async {
    if (_cards.isEmpty) return;
    final idx = _pageController.page?.round() ?? 0;
    if (idx >= _cards.length) return;
    final card = _cards[idx];
    if (!_reviewedIds.contains(card.id)) {
      await _service.markReviewed(card.id);
      setState(() => _reviewedIds.add(card.id));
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
        title: Text(
          'بطاقات ${widget.courseName}',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Remix.shuffle_line, color: AppTheme.accentGold),
            tooltip: 'خلط البطاقات',
            onPressed: _shuffleCards,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentGold))
          : _cards.isEmpty
              ? _buildEmptyState()
              : _buildContent(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Remix.booklet_line, color: Colors.white24, size: 64),
          const SizedBox(height: 16),
          const Text(
            'لا توجد بطاقات تعليمية لهذه الدورة',
            style: TextStyle(color: Colors.white38, fontSize: 16),
          ),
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

  Widget _buildContent() {
    final progress = _reviewedIds.length;
    final total = _cards.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$progress / $total تمت', style: const TextStyle(color: Colors.white54, fontSize: 13)),
              Text('${_cards.length} بطاقة', style: const TextStyle(color: Colors.white38, fontSize: 13)),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _cards.length,
            onPageChanged: (index) {
              if (_showAnswer) {
                _flipController.reverse();
                setState(() => _showAnswer = false);
              }
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: GestureDetector(
                  onTap: _flipCard,
                  child: AnimatedBuilder(
                    animation: _flipAnimation,
                    builder: (context, child) {
                      final isFront = _flipAnimation.value < 0.5;
                      final transform = Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(_flipAnimation.value * 3.14159265);

                      return Transform(
                        transform: transform,
                        child: isFront
                            ? _buildCardFront(index)
                            : _buildCardBack(index),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
        _buildBottomBar(),
      ],
    );
  }

  Widget _buildCardFront(int index) {
    final card = _cards[index];
    final isReviewed = _reviewedIds.contains(card.id);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A237E), Color(0xFF283593)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8)),
        ],
        border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              card.term,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Remix.question_line, color: Colors.white38, size: 16),
                        SizedBox(width: 8),
                        Text('اضغط للكشف عن التعريف', style: TextStyle(color: Colors.white38, fontSize: 13)),
              ],
            ),
          ),
          if (isReviewed)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Remix.checkbox_circle_fill, color: AppTheme.successGreen, size: 16),
                  const SizedBox(width: 4),
                  const Text('تمت المراجعة', style: TextStyle(color: AppTheme.successGreen, fontSize: 12)),
                ],
              ),
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildCardBack(int index) {
    final card = _cards[index];

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: AppTheme.successGreen.withValues(alpha: 0.15), blurRadius: 20, offset: const Offset(0, 8)),
        ],
        border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: Text('التعريف', style: TextStyle(color: Colors.white54, fontSize: 14)),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SingleChildScrollView(
              child: Text(
                card.definition,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 20, height: 1.6),
              ),
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
              children: [
                    Icon(Remix.question_line, color: Colors.white38, size: 16),
                    SizedBox(width: 8),
                    Text('اضغط للعودة', style: TextStyle(color: Colors.white38, fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton.filled(
            onPressed: _previousCard,
            icon: const Icon(Remix.arrow_right_s_line, color: Colors.black),
            style: IconButton.styleFrom(backgroundColor: AppTheme.accentGold),
          ),
          IconButton.filled(
            onPressed: () async {
              await _markReviewed();
              _nextCard();
            },
            icon: const Icon(Remix.check_line, color: Colors.white),
            style: IconButton.styleFrom(backgroundColor: AppTheme.successGreen),
            tooltip: 'تمت المراجعة',
          ),
          IconButton.filled(
            onPressed: _flipCard,
            icon: Icon(_showAnswer ? Remix.refresh_line : Remix.eye_line, color: Colors.black),
            style: IconButton.styleFrom(backgroundColor: AppTheme.accentGold),
          ),
          IconButton.filled(
            onPressed: _nextCard,
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.black),
            style: IconButton.styleFrom(backgroundColor: AppTheme.accentGold),
          ),
        ],
      ),
    );
  }
}
