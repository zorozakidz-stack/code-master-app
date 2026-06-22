import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config/theme.dart';
import '../../config/gradients.dart';
import '../../config/dependencies.dart';
import '../../data/models/course_model.dart';
import '../../data/repositories/course_repository.dart';
import '../../data/repositories/lesson_repository.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  List<CourseModel> _courses = [];
  List<CourseModel> _filteredCourses = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _selectedFilter = 'all';
  Map<String, int> _completedCounts = {};
  String? _favoriteCourseId;
  int _maxLoadedCourses = 10;
  static const int _batchSize = 10;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadCourses() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _maxLoadedCourses = _batchSize;
      });
      final courses = await sl<CourseRepository>().getActiveCourses();
      final progress = await sl<LessonRepository>().getCompletedLessonCountByCourse();
      final prefs = await SharedPreferences.getInstance();
      final favoriteId = prefs.getString('favorite_course');

      List<CourseModel> sorted = List.from(courses);
      if (favoriteId != null) {
        sorted.sort((a, b) {
          if (a.id == favoriteId) return -1;
          if (b.id == favoriteId) return 1;
          return 0;
        });
      }

      setState(() {
        _courses = sorted;
        _filteredCourses = sorted;
        _completedCounts = progress;
        _favoriteCourseId = favoriteId;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'عذراً، فشل تحميل الكورسات. يرجى إعادة المحاولة.';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreCourses() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      _maxLoadedCourses = (_maxLoadedCourses + _batchSize).clamp(0, _filteredCourses.length);
      _isLoadingMore = false;
    });
  }

  void _applyFilters() {
    var filtered = _courses;
    final keyword = _searchController.text.toLowerCase();
    if (keyword.isNotEmpty) {
      filtered = filtered.where((c) =>
        c.title.toLowerCase().contains(keyword) ||
        c.description.toLowerCase().contains(keyword)
      ).toList();
    }
    if (_selectedFilter != 'all') {
      filtered = filtered.where((c) => _matchesDifficulty(c.difficulty, _selectedFilter)).toList();
    }
    _filteredCourses = filtered;
  }

  bool _matchesDifficulty(String difficulty, String filter) {
    switch (filter) {
      case 'beginner':
        return difficulty.contains('مبتدئ');
      case 'intermediate':
        return difficulty.contains('متوسط');
      case 'advanced':
        return difficulty.contains('متقدم');
      default:
        return true;
    }
  }

  void _filterCourses(String keyword) {
    setState(() {
      _applyFilters();
      _currentPage = 0;
      _pageController.jumpToPage(0);
    });
  }

  void _filterByDifficulty(String filter) {
    setState(() {
      _selectedFilter = filter;
      _applyFilters();
      _currentPage = 0;
      _pageController.jumpToPage(0);
    });
  }

  String _toSimpleCourseId(String id) {
    const suffix = '_course';
    return id.endsWith(suffix) ? id.substring(0, id.length - suffix.length) : id;
  }

  LinearGradient _getGradientForCourse(String courseId) {
    final id = courseId.toLowerCase();
    if (id.contains('python')) return AppGradients.pythonGradient;
    if (id.contains('javascript')) return AppGradients.javascriptGradient;
    if (id.contains('java')) return AppGradients.javaGradient;
    if (id.contains('cpp')) return AppGradients.cppGradient;
    if (id.contains('dart')) return AppGradients.dartGradient;
    if (id.contains('sql')) return AppGradients.sqlGradient;
    if (id.contains('html') || id.contains('css')) return AppGradients.htmlCssGradient;
    if (id.contains('cyber')) return AppGradients.cybersecurityGradient;
    if (id.contains('kali')) return AppGradients.kaliGradient;
    if (id.contains('network')) return AppGradients.networkingGradient;
    if (id.contains('automation')) return AppGradients.automationGradient;
    if (id.contains('cloud')) return AppGradients.cloudGradient;
    if (id.contains('block')) return AppGradients.blockchainGradient;
    if (id.contains('iot')) return AppGradients.iotGradient;
    if (id.contains('robot')) return AppGradients.roboticsGradient;
    return AppGradients.defaultGradient;
  }

  IconData _getIconForCourse(String courseId) {
    final id = courseId.toLowerCase();
    if (id.contains('python')) return Remix.terminal_box_line;
    if (id.contains('javascript') || id.contains('typescript')) return Remix.javascript_line;
    if (id.contains('java')) return Remix.java_line;
    if (id.contains('dart')) return Remix.terminal_box_line;
    if (id.contains('sql') && !id.contains('advanced')) return Remix.database_2_line;
    if (id.contains('html') || id.contains('css')) return Remix.html5_line;
    if (id.contains('cyber') || id.contains('kali') || id.contains('malware') || id.contains('forensics') || id.contains('pentest')) return Remix.shield_keyhole_fill;
    if (id.contains('network')) return Remix.wifi_line;
    if (id.contains('automation')) return Remix.robot_2_line;
    if (id.contains('cloud')) return Remix.cloud_line;
    if (id.contains('block')) return Remix.link;
    if (id.contains('iot')) return Remix.remote_control_line;
    if (id.contains('robot')) return Remix.robot_3_line;
    if (id.contains('game') || id.contains('unity') || id.contains('godot') || id.contains('unreal')) return Remix.gamepad_line;
    if (id.contains('blender') || id.contains('davinci')) return Remix.shapes_line;
    if (id.contains('figma')) return Remix.paint_brush_line;
    if (id.contains('git')) return Remix.git_branch_line;
    if (id.contains('docker')) return Remix.box_3_line;
    if (id.contains('cicd')) return Remix.git_pull_request_line;
    if (id.contains('terraform')) return Remix.cloud_line;
    if (id.contains('react') || id.contains('electron')) return Remix.smartphone_line;
    if (id.contains('vite')) return Remix.flashlight_line;
    if (id.contains('testing')) return Remix.test_tube_line;
    if (id.contains('powerbi') || id.contains('data') || id.contains('visualization')) return Remix.pie_chart_line;
    if (id.contains('machine') || id.contains('r_') || id.contains('matlab')) return Remix.bar_chart_line;
    if (id.contains('php')) return Remix.file_code_line;
    if (id.contains('ruby')) return Remix.code_line;
    if (id.contains('swift')) return Remix.apple_line;
    if (id.contains('kotlin')) return Remix.android_line;
    if (id.contains('csharp')) return Remix.window_line;
    if (id.contains('cpp')) return Remix.cpu_line;
    if (id.contains('rust') || id.contains('go')) return Remix.settings_5_line;
    if (id.contains('linux')) return Remix.server_line;
    return Remix.code_box_line;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;

        if (_isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (_errorMessage != null && _courses.isEmpty) {
          return Scaffold(
            body: Container(
              decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Remix.error_warning_line, size: 64, color: AppTheme.accentGold),
                    const SizedBox(height: 16),
                    Text(_errorMessage!, style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
                    const SizedBox(height: 24),
                    ElevatedButton(onPressed: _loadCourses, child: const Text('إعادة المحاولة')),
                  ],
                ),
              ),
            ),
          );
        }

        if (_filteredCourses.isEmpty) {
          return Scaffold(
            body: Container(
              decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
              child: SafeArea(
                child: Column(
                  children: [
                    _buildSearchBar(isDark),
                    _buildFilterBar(isDark),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Remix.search_eye_line, size: 64, color: isDark ? Colors.white10 : Colors.black12),
                            const SizedBox(height: 16),
                            Text('لا توجد نتائج', style: TextStyle(fontSize: 18, color: isDark ? Colors.white30 : Colors.black38)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: _filteredCourses.length < _maxLoadedCourses ? _filteredCourses.length : _maxLoadedCourses,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                    if (index >= _maxLoadedCourses - 3) {
                      _loadMoreCourses();
                    }
                  },
                  itemBuilder: (context, index) {
                    return _buildCoursePage(_filteredCourses[index], index, isDark);
                  },
                ),
                if (_isLoadingMore)
                  const Positioned(
                    bottom: 60,
                    left: 0,
                    right: 0,
                    child: Center(child: CircularProgressIndicator(strokeWidth: 3, color: AppTheme.accentGold)),
                  ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildSearchBar(isDark),
                        _buildFilterBar(isDark),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildPageIndicator(isDark),
                ),
                if (_filteredCourses.length > 1)
                  Positioned(
                    left: 12,
                    top: MediaQuery.of(context).size.height * 0.35,
                    child: _buildScrollArrows(isDark),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              Icon(Remix.search_2_line, color: isDark ? Colors.white38 : Colors.black38, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _filterCourses,
                  style: TextStyle(fontSize: 15, color: isDark ? Colors.white : Colors.black87),
                  decoration: InputDecoration.collapsed(
                    hintText: 'ابحث عن كورس...',
                    hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.black38),
                  ),
                ),
              ),
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: Icon(Remix.close_circle_fill, color: isDark ? Colors.white38 : Colors.black38, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    _filterCourses('');
                  },
                ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideY(begin: -0.1, end: 0);
  }

  Widget _buildFilterBar(bool isDark) {
    final filters = ['all', 'beginner', 'intermediate', 'advanced'];
    final labels = ['الكل', 'مبتدئ', 'متوسط', 'متقدم'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: filters.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final isSelected = _selectedFilter == filters[index];
            return GestureDetector(
              onTap: () => _filterByDifficulty(filters[index]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.accentGold
                      : isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  labels[index],
                  style: TextStyle(
                    color: isSelected ? Colors.black : (isDark ? Colors.white70 : Colors.black54),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCoursePage(CourseModel course, int index, bool isDark) {
    final gradient = _getGradientForCourse(course.id);
    final icon = _getIconForCourse(course.id);
    final isFavorite = course.id == _favoriteCourseId;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: gradient,
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -40,
              child: Icon(icon, color: Colors.white.withValues(alpha: 0.08), size: 200),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(flex: 1),
                  if (isFavorite)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Remix.star_fill, color: Colors.white, size: 16),
                            SizedBox(width: 6),
                            Text('المسار المفضل', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  Center(
                    child: Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: Colors.white, size: 40),
                    ),
                  ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                  const Spacer(flex: 2),
                  Text(
                    course.title,
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, height: 1.2),
                  ).animate().fadeIn().slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 12),
                  Text(
                    course.description,
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14, height: 1.5),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildStatChip('${course.totalLessons}', 'درس', Remix.book_read_line),
                      const SizedBox(width: 12),
                      _buildStatChip(course.difficulty.split(' ').first, '', Remix.bar_chart_line),
                      const SizedBox(width: 12),
                      _buildStatChip('${course.durationWeeks}', 'أسبوع', Remix.time_line),
                    ],
                  ).animate().fadeIn(delay: 200.ms),
                  const SizedBox(height: 16),
                  _buildProgressSection(course, isDark).animate().fadeIn(delay: 250.ms),
                  const Spacer(flex: 2),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () => context.push('/course/${_toSimpleCourseId(course.id)}'),
                      icon: const Icon(Remix.play_circle_fill, size: 22),
                      label: const Text('ابدأ الرحلة', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: gradient.colors.first,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 8,
                        shadowColor: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildStatChip(String value, String unit, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            '$value ${unit.isNotEmpty ? unit : ''}',
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(CourseModel course, bool isDark) {
    final completed = _completedCounts[course.id] ?? 0;
    final total = course.totalLessons;
    final ratio = total > 0 ? completed / total : 0.0;
    return Column(
      children: [
        Row(
          children: [
            Icon(Remix.checkbox_circle_fill, color: AppTheme.accentGold, size: 16),
            const SizedBox(width: 6),
            Text(
              '$completed / $total دروس مكتملة',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentGold),
          ),
        ),
      ],
    );
  }

  Widget _buildPageIndicator(bool isDark) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Remix.arrow_up_s_line, color: isDark ? Colors.white24 : Colors.black26, size: 18),
            const SizedBox(width: 8),
            ...List.generate((_filteredCourses.length > 50 ? 20 : _filteredCourses.length).clamp(0, _maxLoadedCourses), (i) {
              final isActive = i == _currentPage;
              final isNear = (i - _currentPage).abs() <= 2;
              if (!isNear && _filteredCourses.length > 20) return const SizedBox.shrink();
              return AnimatedContainer(
                duration: 300.ms,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: isActive ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: isActive ? AppTheme.accentGold : (isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black12),
                ),
              );
            }),
            const SizedBox(width: 8),
            Icon(Remix.arrow_down_s_line, color: isDark ? Colors.white24 : Colors.black26, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollArrows(bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _NavArrow(
          icon: Remix.arrow_up_s_line,
          onTap: _currentPage > 0
              ? () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                  );
                }
              : null,
          isDark: isDark,
        ),
        const SizedBox(height: 8),
        _NavArrow(
          icon: Remix.arrow_down_s_line,
          onTap: _currentPage < _filteredCourses.length - 1
              ? () {
                  _pageController.nextPage(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                  );
                }
              : null,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _NavArrow extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final bool isDark;

  const _NavArrow({required this.icon, this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final isActive = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.accentGold.withValues(alpha: 0.9)
              : (isDark ? Colors.white.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.15)),
          shape: BoxShape.circle,
          boxShadow: isActive
              ? [BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.4), blurRadius: 8, offset: const Offset(0, 2))]
              : [],
        ),
        child: Icon(icon, color: isActive ? Colors.black : (isDark ? Colors.white38 : Colors.black26), size: 24),
      ),
    );
  }
}
