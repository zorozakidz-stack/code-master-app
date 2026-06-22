import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../config/theme.dart';
import '../../data/datasources/local/database_helper.dart';
import '../widgets/glass_card.dart';

class EbookDetailPage extends StatefulWidget {
  final String bookId;
  const EbookDetailPage({super.key, required this.bookId});

  @override
  State<EbookDetailPage> createState() => _EbookDetailPageState();
}

class _EbookDetailPageState extends State<EbookDetailPage> {
  Map<String, dynamic>? _book;
  bool _isLoading = true;
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    _loadBook();
    _initTts();
  }

  Future<void> _initTts() async {
    await _flutterTts.setLanguage("ar");
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);
    
    _flutterTts.setStartHandler(() => setState(() => _isSpeaking = true));
    _flutterTts.setCompletionHandler(() => setState(() => _isSpeaking = false));
    _flutterTts.setErrorHandler((msg) => setState(() => _isSpeaking = false));
  }

  Future<void> _loadBook() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'ebooks',
      where: 'id = ?',
      whereArgs: [widget.bookId],
    );
    if (maps.isNotEmpty) {
      setState(() {
        _book = maps.first;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleTts() async {
    if (_isSpeaking) {
      await _flutterTts.stop();
      setState(() => _isSpeaking = false);
    } else {
      if (_book != null && _book!['summary'] != null) {
        // تنظيف النص من علامات Markdown لزيادة وضوح النطق
        String cleanText = _book!['summary']
            .replaceAll('#', '')
            .replaceAll('*', '')
            .replaceAll('-', '');
        await _flutterTts.speak(cleanText);
      }
    }
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.surfaceDark,
        body: Center(child: CircularProgressIndicator(color: AppTheme.accentGold)),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppTheme.darkBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBookHeader(),
                      const SizedBox(height: 32),
                      const Divider(color: Colors.white10),
                      const SizedBox(height: 24),
                      _buildSummaryContent(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleTts,
        backgroundColor: AppTheme.accentGold,
        child: Icon(_isSpeaking ? Remix.stop_circle_line : Remix.headphone_line, color: Colors.black),
      ).animate().scale(delay: 500.ms),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Remix.arrow_left_s_line, color: Colors.white, size: 28),
            onPressed: () => context.pop(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _book!['title'],
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Hero(
          tag: 'book_${_book!['id']}',
          child: SizedBox(
            height: 180,
            child: GlassCard(
              padding: EdgeInsets.zero,
              child: Center(
                child: Icon(Remix.book_3_fill, size: 60, color: AppTheme.accentGold.withValues(alpha: 0.8)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _book!['title'],
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                "بواسطة: ${_book!['author']}",
                style: const TextStyle(color: AppTheme.accentGold, fontSize: 14),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Remix.star_fill, color: AppTheme.accentGold, size: 16),
                  const SizedBox(width: 4),
                  Text(_book!['rating'].toString(), style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(width: 16),
                  const Icon(Remix.pages_line, color: Colors.white38, size: 16),
                  const SizedBox(width: 4),
                  Text("${_book!['pages']} صفحة", style: const TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accentGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _book!['category'],
                  style: const TextStyle(color: AppTheme.accentGold, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryContent() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Remix.list_check, color: AppTheme.accentGold, size: 20),
              SizedBox(width: 12),
              Text(
                'ملخص الكتاب الشامل',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            _book!['summary'] ?? 'لا يوجد ملخص متاح حالياً.',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              height: 1.8,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 800.ms);
  }
}
