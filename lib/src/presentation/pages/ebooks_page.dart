import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../data/datasources/local/database_helper.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';

class EbooksPage extends StatefulWidget {
  const EbooksPage({super.key});

  @override
  State<EbooksPage> createState() => _EbooksPageState();
}

class _EbooksPageState extends State<EbooksPage> {
  List<Map<String, dynamic>> _books = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final db = await DatabaseHelper.instance.database;
    final List<Map<String, dynamic>> maps = await db!.query('ebooks', orderBy: 'rating DESC');
    setState(() {
      _books = maps;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;
        final screenWidth = MediaQuery.of(context).size.width;
        final crossAxisCount = screenWidth < 500 ? 2 : 3;

        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
            child: SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator(color: AppTheme.accentGold))
                        : SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24), // Mission 1
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeader()
                                    .animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),
                                const SizedBox(height: 32), // Mission 1
                                _buildBooksGrid(crossAxisCount),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
          Text('المكتبة التقنية', style: Theme.of(context).textTheme.titleLarge),
          IconButton(
            icon: const Icon(Remix.search_2_line, color: AppTheme.accentGold, size: 24),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('الكتب المميزة', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(width: 8),
            const Text('📚', style: TextStyle(fontSize: 32)),
          ],
        ),
        const SizedBox(height: 8),
        Text('اقرأ وتعلم من أفضل المصادر العالمية', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white70)),
      ],
    );
  }

  Widget _buildBooksGrid(int crossAxisCount) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Forced to 2 as requested
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.6,
      ),
      itemCount: _books.length,
      itemBuilder: (context, index) {
        final book = _books[index];
        return _buildBookCard(book, index);
      },
    );
  }

  Widget _buildBookCard(Map book, int index) {
    return GestureDetector(
      onTap: () => context.push('/ebook-detail', extra: book['id']),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.accentGold.withValues(alpha: 0.1), Colors.black26],
                  ),
                ),
                child: Center(
                  child: Hero(
                    tag: 'book_${book['id']}',
                    child: Icon(Remix.book_3_fill, size: 48, color: AppTheme.accentGold.withValues(alpha: 0.7)),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book['title'],
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      book['author'],
                      style: const TextStyle(fontSize: 10, color: Colors.white54),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Remix.star_fill, size: 10, color: AppTheme.accentGold),
                            const SizedBox(width: 4),
                            Text(book['rating'].toString(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Text(
                          book['is_free'] == 1 ? 'مجاني' : '${book['price_coins']} 💰',
                          style: TextStyle(
                            color: book['is_free'] == 1 ? AppTheme.successGreen : AppTheme.accentGold,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => context.push('/ebook-detail', extra: book['id']),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentGold.withValues(alpha: 0.1),
                          foregroundColor: AppTheme.accentGold,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: AppTheme.accentGold.withValues(alpha: 0.3)),
                        ),
                        child: const Text('اقرأ الملخص', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideY(begin: 0.1, end: 0);
  }
}
