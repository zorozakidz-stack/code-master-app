import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/repositories/bookmark_repository.dart';
import '../../data/repositories/download_repository.dart';
import '../../data/repositories/notes_repository.dart';
import '../../services/lesson_history_service.dart';
import '../widgets/glass_card.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _bookmarks = [];
  List<Map<String, dynamic>> _downloads = [];
  List<Map<String, dynamic>> _notes = [];
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    final bookmarks = await sl<BookmarkRepository>().getAllBookmarks();
    final downloads = await sl<DownloadRepository>().getAllDownloads();
    final notes = await sl<NotesRepository>().getAllNotes();
    final history = await LessonHistoryService.instance.getHistory();
    setState(() {
      _bookmarks = bookmarks;
      _downloads = downloads;
      _notes = notes;
      _history = history;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              TabBar(
                controller: _tabController,
                indicatorColor: AppTheme.accentGold,
                labelColor: AppTheme.accentGold,
                unselectedLabelColor: isDark ? Colors.white38 : Colors.black38,
                labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(icon: Icon(Remix.bookmark_3_line, size: 18), text: 'المحفوظات'),
                  Tab(icon: Icon(Remix.download_cloud_2_line, size: 18), text: 'التحميلات'),
                  Tab(icon: Icon(Remix.file_edit_line, size: 18), text: 'الملاحظات'),
                  Tab(icon: Icon(Remix.history_line, size: 18), text: 'السجل'),
                ],
              ),
              if (_isLoading)
                const Expanded(child: Center(child: CircularProgressIndicator(color: AppTheme.accentGold)))
              else
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildBookmarksTab(isDark),
                      _buildDownloadsTab(isDark),
                      _buildNotesTab(isDark),
                      _buildHistoryTab(isDark),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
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
          const Text('المكتبة', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const Spacer(),
          Icon(Remix.bookmark_3_fill, color: AppTheme.accentGold, size: 24),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String message, String subMessage, {double iconSize = 48}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: iconSize, color: Colors.white24),
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(fontSize: 16, color: Colors.white38)),
          const SizedBox(height: 6),
          Text(subMessage, style: const TextStyle(fontSize: 13, color: Colors.white24)),
        ],
      ),
    );
  }


  Widget _buildBookmarksTab(bool isDark) {
    if (_bookmarks.isEmpty) {
      return _buildEmptyState(Remix.bookmark_3_line, 'لا توجد دروس محفوظة', 'اضغط على علامة النجمة بجانب أي درس لحفظه');
    }
    return RefreshIndicator(
      color: AppTheme.accentGold,
      onRefresh: _loadAll,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        itemCount: _bookmarks.length,
        itemBuilder: (context, index) {
          final b = _bookmarks[index];
          return _buildBookmarkCard(b, isDark, index);
        },
      ),
    );
  }

  Widget _buildDownloadsTab(bool isDark) {
    if (_downloads.isEmpty) {
      return _buildEmptyState(Remix.download_cloud_2_line, 'لا توجد تحميلات', 'حمّل الدروس للوصول إليها بدون إنترنت');
    }
    return RefreshIndicator(
      color: AppTheme.accentGold,
      onRefresh: _loadAll,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        itemCount: _downloads.length,
        itemBuilder: (context, index) {
          final d = _downloads[index];
          return _buildDownloadCard(d, isDark, index);
        },
      ),
    );
  }

  Widget _buildNotesTab(bool isDark) {
    if (_notes.isEmpty) {
      return _buildEmptyState(Remix.file_edit_line, 'لا توجد ملاحظات', 'أضف ملاحظاتك على الدروس من شاشة الدرس');
    }
    return RefreshIndicator(
      color: AppTheme.accentGold,
      onRefresh: _loadAll,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        itemCount: _notes.length,
        itemBuilder: (context, index) {
          return _buildNoteCard(_notes[index], isDark, index);
        },
      ),
    );
  }

  Widget _buildHistoryTab(bool isDark) {
    if (_history.isEmpty) {
      return _buildEmptyState(Remix.history_line, 'لا توجد دروس مشاهد مؤخراً', 'سيظهر هنا تاريخ الدروس التي تفتحها');
    }
    return RefreshIndicator(
      color: AppTheme.accentGold,
      onRefresh: _loadAll,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final h = _history[index];
          return _buildHistoryCard(h, isDark, index);
        },
      ),
    );
  }

  Widget _buildBookmarkCard(Map<String, dynamic> bookmark, bool isDark, int index) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppTheme.accentGold.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Remix.bookmark_3_fill, color: AppTheme.accentGold, size: 20),
        ),
        title: Text(bookmark['lesson_title'] ?? '', style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text('المسار: ${bookmark['course_id']}', style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
        trailing: IconButton(
          icon: const Icon(Remix.delete_bin_line, color: AppTheme.errorRed, size: 20),
          onPressed: () async {
            await sl<BookmarkRepository>().toggleBookmark(bookmark['lesson_id'], '', '');
            _loadAll();
          },
        ),
        onTap: () => context.push('/lesson-detail', extra: bookmark['lesson_id']),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildDownloadCard(Map<String, dynamic> download, bool isDark, int index) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppTheme.successGreen.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Remix.download_cloud_2_fill, color: AppTheme.successGreen, size: 20),
        ),
        title: Text(download['lesson_title'] ?? '', style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text('المسار: ${download['course_id']}', style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
        trailing: IconButton(
          icon: const Icon(Remix.delete_bin_line, color: AppTheme.errorRed, size: 20),
          onPressed: () async {
            await sl<DownloadRepository>().toggleDownload(download['lesson_id'], '', '', '');
            _loadAll();
          },
        ),
        onTap: () => context.push('/lesson-detail', extra: download['lesson_id']),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildNoteCard(Map<String, dynamic> note, bool isDark, int index) {
    final lessonId = note['lesson_id'] ?? '';
    final noteText = note['note_text'] ?? '';
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppTheme.warningOrange.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Remix.file_edit_fill, color: AppTheme.warningOrange, size: 20),
        ),
        title: Text(lessonId, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(noteText, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: isDark ? Colors.white38 : Colors.black38, fontSize: 12)),
        trailing: IconButton(
          icon: const Icon(Remix.delete_bin_line, color: AppTheme.errorRed, size: 20),
          onPressed: () async {
            await sl<NotesRepository>().deleteNote(lessonId);
            _loadAll();
          },
        ),
        onTap: () => context.push('/lesson-detail', extra: lessonId),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildHistoryCard(Map<String, dynamic> item, bool isDark, int index) {
    final lessonTitle = item['lesson_title'] ?? '';
    final courseId = item['course_id'] ?? '';
    final lessonId = item['lesson_id'] ?? '';
    final viewedAt = item['viewed_at'] as String? ?? '';
    final dateStr = viewedAt.length >= 10 ? viewedAt.substring(0, 10) : '';
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppTheme.accentGold.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Remix.eye_line, color: AppTheme.accentGold, size: 20),
        ),
        title: Text(lessonTitle.isNotEmpty ? lessonTitle : lessonId,
            style: const TextStyle(fontSize: 13, color: Colors.white)),
        subtitle: Row(
          children: [
            if (courseId.isNotEmpty)
              Text(courseId, style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11)),
            if (courseId.isNotEmpty && dateStr.isNotEmpty)
              Text(' • ', style: TextStyle(color: Colors.white.withValues(alpha: 0.2), fontSize: 11)),
            if (dateStr.isNotEmpty)
              Text(dateStr, style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11)),
          ],
        ),
        onTap: () => context.push('/lesson-detail', extra: lessonId),
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
  }
}
