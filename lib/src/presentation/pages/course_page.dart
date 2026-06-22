import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shimmer/shimmer.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/models/lesson_data.dart';
import 'lesson_map_page.dart';
import 'flashcard_screen.dart';
import 'adaptive_quiz_screen.dart';
import 'project_screen.dart';
import 'certificate_screen.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../services/certificate_service.dart';
import '../widgets/share_card.dart';
import '../../data/repositories/bookmark_repository.dart';
import '../../data/repositories/download_repository.dart';
import '../../data/repositories/notes_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../services/star_service.dart';
import '../../services/achievement_service.dart';
import '../../services/course_download_service.dart';

class CoursePage extends StatefulWidget {
  final String courseId;
  const CoursePage({super.key, required this.courseId});

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage> {
  List<LessonData> _allLessons = [];
  List<LessonData> _filteredLessons = [];
  bool _isLoading = true;
  String _errorMessage = '';
  int _currentLevelIndex = 0;
  int _completedCount = 0;
  int _starBalance = 0;
  String _searchQuery = '';
  bool _isSearching = false;
  int _completionFilter = 0;
  int _bookmarkFilter = 0;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _lessonScrollController = ScrollController();
  bool _showBackToTop = false;
  bool _showMapView = false;

  static const int lessonsPerLevel = 20;
  final List<String> _levelNames = ['\u0645\u0628\u062a\u062f\u0626', '\u0645\u062a\u0648\u0633\u0637', '\u0645\u062a\u0642\u062f\u0645'];

  String get _cleanCourseId {
    const suffix = '_course';
    return widget.courseId.endsWith(suffix)
        ? widget.courseId.substring(0, widget.courseId.length - suffix.length)
        : widget.courseId;
  }

  @override
  void initState() {
    super.initState();
    _loadData();
    _lessonScrollController.addListener(() {
      if (_lessonScrollController.offset > 400 && !_showBackToTop) {
        setState(() => _showBackToTop = true);
      } else if (_lessonScrollController.offset <= 400 && _showBackToTop) {
        setState(() => _showBackToTop = false);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _lessonScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      debugPrint('=== DEBUG: Loading course ===');
      debugPrint('Course ID: ${widget.courseId}, clean: $_cleanCourseId');

      Map<String, dynamic> jsonData;
      Map<String, dynamic>? remoteData;
      try {
        remoteData = await CourseDownloadService.instance.getCourseData(_cleanCourseId);
      } catch (e) {
        debugPrint('getCourseData threw: $e');
      }
      if (remoteData != null) {
        jsonData = remoteData;
        debugPrint('Loaded from GitHub/SQLite');
      } else {
        final String filePath = 'assets/data/curriculum/${_cleanCourseId}_course.json';
        debugPrint('GitHub/SQLite returned null, falling back to assets: $filePath');
        final String jsonString = await rootBundle.loadString(filePath);
        jsonData = jsonDecode(jsonString);
        debugPrint('Loaded from assets OK');
      }
      final List<dynamic> lessonsJson = jsonData['lessons'] ?? [];
      debugPrint('Lessons count from JSON: ${lessonsJson.length}');

      final List<LessonData> parsed = [];
      for (final item in lessonsJson) {
        parsed.add(LessonData(
          id: item['id'] as String? ?? '',
          title: item['title'] as String? ?? '',
          description: item['description'] as String? ?? '',
          shortDescription: item['short_description'] as String?,
          orderNumber: item['order_number'] as int? ?? 0,
          xpReward: item['xp_reward'] as int? ?? 10,
        ));
      }
      parsed.sort((a, b) => a.orderNumber.compareTo(b.orderNumber));

      int completedHere = 0;
      int stars = 0;

      final Set<String> completedIds = {};
      try {
        final db = await DatabaseHelper.instance.database;
        if (db != null) {
          try {
            await db.execute('CREATE TABLE IF NOT EXISTS completed_lessons (id TEXT PRIMARY KEY, lesson_id TEXT NOT NULL UNIQUE, course_id TEXT NOT NULL, completed_at TEXT NOT NULL)');
            final completedMaps = await db.query('completed_lessons', columns: ['lesson_id']);
            for (final m in completedMaps) {
              final lid = m['lesson_id'] as String?;
              if (lid != null) completedIds.add(lid);
            }
          } catch (e) {
            debugPrint('Completed lessons error (non-critical): $e');
          }

          try {
            final bmMaps = await db.query('bookmarks', columns: ['lesson_id']);
            final bmIds = bmMaps.map((m) => m['lesson_id'] as String?).whereType<String>().toSet();
            for (final lesson in parsed) {
              if (bmIds.contains(lesson.id)) lesson.isBookmarked = true;
            }
          } catch (e) {
            debugPrint('Bookmarks error (non-critical): $e');
          }

          try {
            final dlMaps = await db.query('downloads', columns: ['lesson_id']);
            final dlIds = dlMaps.map((m) => m['lesson_id'] as String?).whereType<String>().toSet();
            for (final lesson in parsed) {
              if (dlIds.contains(lesson.id)) lesson.isDownloaded = true;
            }
          } catch (e) {
            debugPrint('Downloads error (non-critical): $e');
          }

          try {
            final noteMaps = await db.query('lesson_notes', columns: ['lesson_id']);
            final noteIds = noteMaps.map((m) => m['lesson_id'] as String?).whereType<String>().toSet();
            for (final lesson in parsed) {
              if (noteIds.contains(lesson.id)) lesson.hasNotes = true;
            }
          } catch (e) {
            debugPrint('Notes error (non-critical): $e');
          }
        }
      } catch (e) {
        debugPrint('Database unavailable (non-critical): $e');
      }
      if (completedIds.isEmpty) {
        try {
          final prefs = await SharedPreferences.getInstance();
          final saved = prefs.getStringList('completed_lessons') ?? [];
          completedIds.addAll(saved);
        } catch (_) {}
      }
      for (final lesson in parsed) {
        if (completedIds.contains(lesson.id)) {
          lesson.isCompleted = true;
          completedHere++;
        }
      }

      try {
        stars = await StarService.instance.getStarBalance();
      } catch (e) {
        debugPrint('StarService error (non-critical): $e');
      }

      if (!mounted) return;
      setState(() {
        _allLessons = parsed;
        _completedCount = completedHere;
        _starBalance = stars;
        _isLoading = false;
        _applyFilter();
      });
    } catch (e) {
      debugPrint('Error loading lessons for ${widget.courseId}: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage = '\u0641\u0634\u0644 \u062a\u062d\u0645\u064a\u0644 \u0627\u0644\u062f\u0631\u0648\u0633. \u064a\u0631\u062c\u0649 \u0627\u0644\u0645\u062d\u0627\u0648\u0644\u0629 \u0644\u0627\u062d\u0642\u0627\u064b';
        _isLoading = false;
      });
    }
  }

  void _applyFilter() {
    final start = _currentLevelIndex * lessonsPerLevel;
    final end = (start + lessonsPerLevel > _allLessons.length) ? _allLessons.length : start + lessonsPerLevel;
    List<LessonData> levelLessons = _allLessons.sublist(start, end);

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      levelLessons = levelLessons.where((l) =>
        l.title.toLowerCase().contains(q) ||
        (l.shortDescription?.toLowerCase().contains(q) ?? false) ||
        l.description.toLowerCase().contains(q)
      ).toList();
    }

    if (_completionFilter == 1) {
      levelLessons = levelLessons.where((l) => l.isCompleted).toList();
    } else if (_completionFilter == 2) {
      levelLessons = levelLessons.where((l) => !l.isCompleted).toList();
    }

    if (_bookmarkFilter == 1) {
      levelLessons = levelLessons.where((l) => l.isBookmarked).toList();
    }

    setState(() {
      _filteredLessons = levelLessons;
    });
  }

  Future<void> _onToggleBookmark(LessonData lesson) async {
    final repo = sl<BookmarkRepository>();
    await repo.toggleBookmark(lesson.id, lesson.title, widget.courseId);
    setState(() {
      lesson.isBookmarked = !lesson.isBookmarked;
    });
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(lesson.isBookmarked ? 'تم الحفظ' : 'تم إزالة الحفظ'),
        backgroundColor: AppTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _onToggleDownload(LessonData lesson) async {
    final repo = sl<DownloadRepository>();
    await repo.toggleDownload(lesson.id, lesson.title, widget.courseId, '');
    setState(() {
      lesson.isDownloaded = !lesson.isDownloaded;
    });
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(lesson.isDownloaded ? 'تم التحميل' : 'تم إزالة التحميل'),
        backgroundColor: AppTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _onNotesTap(LessonData lesson) async {
    final repo = sl<NotesRepository>();
    String? existingNote;
    try {
      existingNote = await repo.getNote(lesson.id);
    } catch (_) {}
    final controller = TextEditingController(text: existingNote ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : Colors.white,
          title: Text('\u0645\u0644\u0627\u062d\u0638\u0627\u062a \u0627\u0644\u062f\u0631\u0633', style: TextStyle(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)),
          content: SizedBox(
            width: double.maxFinite,
            child: TextField(
              controller: controller,
              maxLines: 5,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: '\u0627\u0643\u062a\u0628 \u0645\u0644\u0627\u062d\u0638\u0627\u062a\u0643...',
                hintTextDirection: TextDirection.rtl,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Theme.of(context).brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade100,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('\u0625\u0644\u063a\u0627\u0621'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
              child: const Text('\u062d\u0641\u0638'),
            ),
          ],
        ),
      ),
    );
    if (result != null) {
      await repo.saveNote(lesson.id, result);
      setState(() {
        lesson.hasNotes = result.isNotEmpty;
      });
    }
  }

  Future<void> _onCompleteLesson(LessonData lesson) async {
    if (lesson.isCompleted) return;
    final db = await DatabaseHelper.instance.database;
    bool saved = false;
    if (db != null) {
      try {
        await db.insert('completed_lessons', {
          'id': '${lesson.id}_${DateTime.now().millisecondsSinceEpoch}',
          'lesson_id': lesson.id,
          'course_id': widget.courseId,
          'completed_at': DateTime.now().toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        saved = true;
      } catch (e) {
        debugPrint('Error saving completed lesson: $e');
      }
    }
    if (!saved) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final list = prefs.getStringList('completed_lessons') ?? [];
        if (!list.contains(lesson.id)) {
          list.add(lesson.id);
          await prefs.setStringList('completed_lessons', list);
        }
        saved = true;
      } catch (_) {}
    }
    await sl<UserRepository>().addXP(lesson.xpReward);
    await sl<UserRepository>().addCoins(5);

    final newStars = await StarService.instance.getStarBalance();

    final totalCompleted = _completedCount + 1;
    if (context.mounted) {
      await AchievementService.instance.checkLessonMilestones(totalCompleted, context);
    }

    if (!mounted) return;
    setState(() {
      lesson.isCompleted = true;
      _completedCount = totalCompleted;
      _starBalance = newStars;
    });

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم إكمال الدرس! +${lesson.xpReward} XP'),
          backgroundColor: AppTheme.successGreen,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'مشاركة',
            textColor: Colors.white,
            onPressed: () => _shareLessonCompletion(context, lesson),
          ),
        ),
      );
    }

    if (totalCompleted >= _allLessons.length && context.mounted) {
      final userName = await _userName();
      final generated = await CertificateService.instance.checkAndGenerateCertificate(
        widget.courseId, _courseDisplayName(), userName, _allLessons.length, totalCompleted,
      );
      if (generated && context.mounted) {
        final certs = await CertificateService.instance.getAllCertificates();
        final cert = certs.where((c) => c.courseId == widget.courseId).firstOrNull;
        if (cert != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('تهانينا! لقد أكملت المسار بالكامل! تم إصدار شهادتك.'),
              backgroundColor: AppTheme.accentGold,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
              action: SnackBarAction(
                label: 'عرض الشهادة',
                textColor: Colors.black,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CertificateScreen(certificate: cert))),
              ),
            ),
          );
        }
      }
    }
  }

  Future<String> _userName() async {
    try {
      final user = await sl<UserRepository>().getUser();
      return user.name;
    } catch (_) {
      return 'مستخدم';
    }
  }

  Future<void> _shareLessonCompletion(BuildContext context, LessonData lesson) async {
    final key = GlobalKey();
    final name = await _userName();
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          content: RepaintBoundary(
            key: key,
            child: ShareCard(
              userName: name,
              achievementTitle: 'أكملت درساً في Code Master!',
              achievementDetail: lesson.title,
              xpText: '+${lesson.xpReward} XP',
              dateText: dateStr,
              icon: Remix.flashlight_fill,
              iconColor: AppTheme.accentGold,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء', style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                captureAndShareCard(
                  repaintKey: key,
                  context: context,
                  text: '🖥️ أكملت درس "${lesson.title}" في Code Master! +${lesson.xpReward} XP',
                );
              },
              icon: const Icon(Remix.share_line, size: 18),
              label: const Text('مشاركة'),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentGold, foregroundColor: Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  void _onLessonTap(LessonData lesson) {
    context.push('/lesson-detail', extra: lesson.id);
  }

  void _onSearchChanged(String value) {
    _searchQuery = value.trim();
    _applyFilter();
  }

  String _courseDisplayName() {
    final map = {
      'python': '\u0628\u0627\u064a\u062b\u0648\u0646',
      'javascript': '\u062C\u0627\u0641\u0627\u0633\u0643\u0631\u064A\u0628\u062A',
      'java': '\u062C\u0627\u0641\u0627',
      'cpp': 'C++',
      'dart': 'Dart',
      'flutter_advanced': 'Flutter \u0645\u062A\u0642\u062F\u0645',
      'sql': 'SQL',
      'html_css': 'HTML & CSS',
      'cybersecurity': '\u0627\u0644\u0623\u0645\u0646 \u0627\u0644\u0633\u064A\u0628\u0631\u0627\u0646\u064A',
      'kali_linux': 'Kali Linux',
      'networking': '\u0627\u0644\u0634\u0628\u0643\u0627\u062A',
      'data_science': '\u0639\u0644\u0645 \u0627\u0644\u0628\u064A\u0627\u0646\u0627\u062A',
      'machine_learning': '\u0627\u0644\u062A\u0639\u0644\u0645 \u0627\u0644\u0622\u0644\u064A',
      'deep_learning': '\u0627\u0644\u062A\u0639\u0644\u0645 \u0627\u0644\u0639\u0645\u064A\u0642',
      'react': 'React',
      'react_native': 'React Native',
      'angular': 'Angular',
      'vue': 'Vue.js',
      'nodejs': 'Node.js',
      'php': 'PHP',
      'ruby': 'Ruby',
      'go': 'Go',
      'rust': 'Rust',
      'swift': 'Swift',
      'kotlin': 'Kotlin',
      'csharp': 'C#',
      'docker': 'Docker',
      'kubernetes': 'Kubernetes',
      'aws': 'AWS',
      'azure': 'Azure',
      'gcp': 'GCP',
      'devops': 'DevOps',
      'git': 'Git',
      'blockchain': 'Blockchain',
      'iot': 'IoT',
      'robotics': '\u0627\u0644\u0631\u0648\u0628\u0648\u062A\u0627\u062A',
      'automation': '\u0627\u0644\u0623\u062A\u0645\u062A\u0629',
      'mobile_development': '\u062A\u0637\u0648\u064A\u0631 \u062A\u0637\u0628\u064A\u0642\u0627\u062A \u0627\u0644\u062C\u0648\u0627\u0644',
      'system_design': '\u062A\u0635\u0645\u064A\u0645 \u0627\u0644\u0623\u0646\u0638\u0645\u0629',
      'microservices': 'Microservices',
      'api_development': 'API \u062A\u0637\u0648\u064A\u0631',
      'software_testing': '\u0627\u062E\u062A\u0628\u0627\u0631 \u0627\u0644\u0628\u0631\u0645\u062C\u064A\u0627\u062A',
      'database_admin': '\u0625\u062F\u0627\u0631\u0629 \u0642\u0648\u0627\u0639\u062F \u0627\u0644\u0628\u064A\u0627\u0646\u0627\u062A',
      'linux_admin': '\u0625\u062F\u0627\u0631\u0629 \u0644\u064A\u0646\u0643\u0633',
      'agile': 'Agile',
      'typescript': 'TypeScript',
      'ai': '\u0627\u0644\u0630\u0643\u0627\u0621 \u0627\u0644\u0627\u0635\u0637\u0646\u0627\u0639\u064A',
    };
    return map[_cleanCourseId] ?? _cleanCourseId.replaceAll('_', ' ').toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF5F5F5);
    final textColor = isDark ? Colors.white : const Color(0xFF1A1A1A);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(title: Text(_courseDisplayName()), backgroundColor: bgColor, foregroundColor: textColor),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: Shimmer.fromColors(
            baseColor: isDark ? const Color(0xFF2A2A2A) : Colors.grey.shade300,
            highlightColor: isDark ? const Color(0xFF3A3A3A) : Colors.grey.shade100,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 8,
              itemBuilder: (context, index) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                height: 120,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(title: Text(_courseDisplayName()), backgroundColor: bgColor, foregroundColor: textColor),
        body: Center(child: Text(_errorMessage, style: TextStyle(color: textColor))),
      );
    }

    if (_allLessons.isEmpty) {
      return Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(title: Text(_courseDisplayName()), backgroundColor: bgColor, foregroundColor: textColor),
        body: Center(child: Text('\u0644\u0627 \u062A\u0648\u062C\u062F \u062F\u0631\u0648\u0633 \u0644\u0647\u0630\u0627 \u0627\u0644\u0645\u0633\u0627\u0631', style: TextStyle(color: textColor))),
      );
    }

    final totalLessons = _allLessons.length;
    if (totalLessons == 0 && !_isLoading) {
      debugPrint('Warning: totalLessons is 0, _allLessons.length=${_allLessons.length}');
    }
    final completionPercent = totalLessons > 0 ? (_completedCount / totalLessons) : 0.0;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Remix.arrow_right_line, color: textColor),
          onPressed: () => context.pop(),
        ),
        title: Text(_courseDisplayName(), style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: bgColor,
        foregroundColor: textColor,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(
            value: completionPercent,
            backgroundColor: Colors.white10,
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentGold),
            minHeight: 3,
          ),
        ),
        actions: [
          if (_isSearching)
            SizedBox(
              width: 160,
              child: TextField(
                controller: _searchController,
                autofocus: true,
                textDirection: TextDirection.rtl,
                style: TextStyle(color: textColor, fontSize: 14),
                decoration: InputDecoration(
                  hintText: '\u0628\u062D\u062B...',
                  hintTextDirection: TextDirection.rtl,
                  hintStyle: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 14),
                  border: InputBorder.none,
                  filled: true,
                  fillColor: isDark ? Colors.white10 : Colors.grey.shade200,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  suffixIcon: IconButton(
                    icon: Icon(Remix.close_line, color: textColor, size: 18),
                    onPressed: () {
                      setState(() { _isSearching = false; });
                      _searchController.clear();
                      _searchQuery = '';
                      _applyFilter();
                    },
                  ),
                ),
                onChanged: _onSearchChanged,
              ),
            )
          else
            IconButton(
              icon: Icon(Remix.search_line, color: textColor),
              onPressed: () => setState(() { _isSearching = true; }),
            ),
          IconButton(
            icon: Icon(_showMapView ? Remix.list_check : Remix.map_2_line, color: textColor),
            tooltip: _showMapView ? 'عرض القائمة' : 'الخريطة التفاعلية',
            onPressed: () => setState(() => _showMapView = !_showMapView),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Remix.star_fill, color: AppTheme.accentGold, size: 20),
                const SizedBox(width: 4),
                Text('$_starBalance', style: TextStyle(color: AppTheme.accentGold, fontWeight: FontWeight.bold, fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              backgroundColor: AppTheme.accentGold,
              onPressed: () => _lessonScrollController.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut),
              child: const Icon(Remix.arrow_up_s_line, color: Colors.black),
            )
          : null,
      body: _showMapView
          ? LessonMapPage(
              courseId: widget.courseId,
              courseName: _courseDisplayName(),
              lessons: _filteredLessons,
            )
          : Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                children: [
                  _buildProgressCard(totalLessons, completionPercent, isDark, textColor),
                  _buildSmartFilters(isDark),
                  _buildLevelTabs(isDark),
                  Expanded(child: _buildLessonList(isDark, textColor)),
                ],
              ),
            ),
    );
  }

  Widget _buildProgressCard(int totalLessons, double completionPercent, bool isDark, Color textColor) {
    final percentDisplay = (completionPercent * 100).toInt();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A237E), Color(0xFFD4AF37)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('\u062A\u0642\u062F\u0645\u0643 \u0641\u064A \u0627\u0644\u0645\u0633\u0627\u0631', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              Text('$percentDisplay%', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('$_completedCount', style: const TextStyle(color: Colors.white, fontSize: 14)),
              const Text(' / ', style: TextStyle(color: Colors.white70, fontSize: 14)),
              Text('$totalLessons', style: const TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(width: 4),
              const Text('\u062F\u0631\u0633', style: TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: completionPercent,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => FlashcardScreen(
                      courseId: _cleanCourseId,
                      courseName: _courseDisplayName(),
                    ),
                  )),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Remix.booklet_line, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('بطاقات تعليمية', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => AdaptiveQuizScreen(
                      courseId: _cleanCourseId,
                      courseName: _courseDisplayName(),
                    ),
                  )),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Remix.questionnaire_line, color: AppTheme.accentGold, size: 18),
                        SizedBox(width: 8),
                        Text('اختبار', style: TextStyle(color: AppTheme.accentGold, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ProjectScreen(
                      courseId: _cleanCourseId,
                      courseTitle: _courseDisplayName(),
                    ),
                  )),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Remix.code_box_line, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('مشاريع', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
              ],
            ),
            if (completionPercent >= 1.0) ...[
              const SizedBox(height: 12),
              FutureBuilder<bool>(
                future: CertificateService.instance.hasCertificate(widget.courseId),
                builder: (ctx, snap) {
                  if (snap.data != true) return const SizedBox.shrink();
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final certs = await CertificateService.instance.getAllCertificates();
                        final cert = certs.where((c) => c.courseId == widget.courseId).firstOrNull;
                        if (cert != null && context.mounted) {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => CertificateScreen(certificate: cert)));
                        }
                      },
                      icon: const Icon(Remix.award_fill, color: Colors.black),
                      label: const Text('عرض الشهادة', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGold,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      );
    }

  Widget _buildSmartFilters(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _filterChip('الكل', _completionFilter == 0, () => setState(() { _completionFilter = 0; _applyFilter(); }), isDark),
                  const SizedBox(width: 8),
                  _filterChip('مكتمل', _completionFilter == 1, () => setState(() { _completionFilter = 1; _applyFilter(); }), isDark),
                  const SizedBox(width: 8),
                  _filterChip('غير مكتمل', _completionFilter == 2, () => setState(() { _completionFilter = 2; _applyFilter(); }), isDark),
                  const SizedBox(width: 8),
                  _filterChip('مفضلة', _bookmarkFilter == 1, () => setState(() { _bookmarkFilter = _bookmarkFilter == 1 ? 0 : 1; _applyFilter(); }), isDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool isSelected, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.accentGold : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.accentGold : Colors.white.withValues(alpha: 0.1)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : (isDark ? Colors.white70 : Colors.grey.shade700),
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildLevelTabs(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: List.generate(3, (i) {
          final isSelected = _currentLevelIndex == i;
          final start = i * lessonsPerLevel + 1;
          final end = ((i + 1) * lessonsPerLevel).clamp(0, _allLessons.length);
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () {
                  if (i != _currentLevelIndex) {
                    setState(() {
                      _currentLevelIndex = i;
                      _applyFilter();
                    });
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.accentGold : (isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppTheme.accentGold : Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _levelNames[i],
                        style: TextStyle(
                          color: isSelected ? Colors.black : (isDark ? Colors.white70 : Colors.grey.shade700),
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$start - $end',
                        style: TextStyle(
                          color: isSelected ? Colors.black87 : (isDark ? Colors.white38 : Colors.grey.shade500),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLessonList(bool isDark, Color textColor) {
    if (_filteredLessons.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Remix.search_eye_line, color: Colors.white24, size: 48),
            const SizedBox(height: 12),
            const Text('\u0644\u0627 \u062A\u0648\u062C\u062F \u0646\u062A\u0627\u0626\u062C', style: TextStyle(color: Colors.white38, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _lessonScrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      itemCount: _filteredLessons.length,
      itemBuilder: (context, index) {
        final lesson = _filteredLessons[index];
        final lessonNumber = (_currentLevelIndex * lessonsPerLevel) + index + 1;
        return _buildLessonCard(lesson, lessonNumber, isDark, textColor);
      },
    );
  }

  Widget _buildLessonCard(LessonData lesson, int lessonNumber, bool isDark, Color textColor) {
    final circleColor = lesson.isCompleted ? AppTheme.successGreen : (isDark ? AppTheme.accentGold : const Color(0xFF1565C0));
    final desc = lesson.shortDescription ?? (lesson.description.isNotEmpty ? lesson.description : '\u062A\u0639\u0644\u0645 \u0627\u0644\u0645\u0632\u064A\u062F \u0639\u0646 \u0647\u0630\u0627 \u0627\u0644\u0645\u0648\u0636\u0648\u0639');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: isDark ? 0 : 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _onLessonTap(lesson),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: circleColor.withValues(alpha: lesson.isCompleted ? 0.8 : 0.15),
                    ),
                    child: Center(
                      child: Text(
                        '${lesson.orderNumber}',
                        style: TextStyle(
                          color: lesson.isCompleted ? Colors.white : circleColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson.title,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          desc,
                          style: TextStyle(
                            color: isDark ? Colors.white54 : Colors.grey.shade600,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Tooltip(message: lesson.isBookmarked ? 'إزالة الحفظ' : 'حفظ', child: _ActionButton(
                    icon: lesson.isBookmarked ? Remix.star_fill : Remix.star_line,
                    color: lesson.isBookmarked ? AppTheme.accentGold : (isDark ? Colors.white38 : Colors.grey),
                    label: lesson.isBookmarked ? '\u0645\u062D\u0641\u0648\u0638' : '\u062D\u0641\u0638',
                    onTap: () => _onToggleBookmark(lesson),
                  )),
                  Container(width: 1, height: 24, color: isDark ? Colors.white10 : Colors.grey.shade300),
                  Tooltip(message: lesson.isDownloaded ? 'إزالة التحميل' : 'تحميل', child: _ActionButton(
                    icon: lesson.isDownloaded ? Remix.download_cloud_2_fill : Remix.download_cloud_2_line,
                    color: lesson.isDownloaded ? AppTheme.successGreen : (isDark ? Colors.white38 : Colors.grey),
                    label: lesson.isDownloaded ? '\u0645\u062D\u0645\u0644' : '\u062A\u062D\u0645\u064A\u0644',
                    onTap: () => _onToggleDownload(lesson),
                  )),
                  Container(width: 1, height: 24, color: isDark ? Colors.white10 : Colors.grey.shade300),
                  Tooltip(message: lesson.hasNotes ? 'عرض الملاحظات' : 'إضافة ملاحظة', child: _ActionButton(
                    icon: lesson.hasNotes ? Remix.file_edit_fill : Remix.file_edit_line,
                    color: lesson.hasNotes ? AppTheme.warningOrange : (isDark ? Colors.white38 : Colors.grey),
                    label: lesson.hasNotes ? '\u0645\u0644\u0627\u062D\u0638\u0627\u062A' : '\u0645\u0644\u0627\u062D\u0638\u0629',
                    onTap: () => _onNotesTap(lesson),
                  )),
                  Container(width: 1, height: 24, color: isDark ? Colors.white10 : Colors.grey.shade300),
                  Tooltip(message: lesson.isCompleted ? 'مكتمل' : 'إكمال الدرس', child: _ActionButton(
                    icon: lesson.isCompleted ? Remix.checkbox_circle_fill : Remix.checkbox_circle_line,
                    color: lesson.isCompleted ? AppTheme.successGreen : (isDark ? Colors.white38 : Colors.grey),
                    label: lesson.isCompleted ? '\u0645\u0643\u062A\u0645\u0644' : '\u0625\u0643\u0645\u0627\u0644',
                    onTap: lesson.isCompleted ? null : () => _onCompleteLesson(lesson),
                  )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({required this.icon, required this.color, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: color, fontSize: 10)),
        ],
      ),
    );
  }
}


