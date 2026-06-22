import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/models/user_model.dart';
import '../../data/models/progress_model.dart';
import '../widgets/glass_card.dart';
import '../widgets/ad_banner.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/streak_service.dart';
import '../../services/daily_reward_service.dart';
import '../../services/review_service.dart';
import '../../services/rate_app_service.dart';
import '../../services/mentor_service.dart';
import '../../services/recommendation_service.dart';
import '../../services/cloud_backup_service.dart';
import '../../config/gradients.dart';
import '../../data/models/lesson_model.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/lesson_repository.dart';
import '../widgets/weekly_report_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ProgressModel? _lastProgress;
  UserModel? _user;
  List<LessonModel> _recentLessons = [];
  bool _isLoading = true;
  // ignore: unused_field
  bool _isInDanger = false;
  int _currentStreak = 0;
  int _level = 1;
  int _xp = 0;
  int _dueReviewCount = 0;
  String _mentorMessage = '';
  RecommendedCourse? _recommendedCourse;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = await sl<UserRepository>().getUser();
      final recent = await sl<LessonRepository>().getLastLessons(3);
      final inDanger = await StreakService.instance.isStreakInDanger();
      
      final currentStreak = user.streak;
      final level = user.level;
      final xp = user.xp;
      final dueReviews = await ReviewService.instance.getDueReviewCount();
      final completedLessons = await sl<LessonRepository>().getCompletedLessonCount();
      final mentorMessage = MentorService.instance.getMessage(completedLessons, currentStreak);
      final recommendedCourse = await RecommendationService.instance.getRecommendation();

      setState(() {
        _user = user;
        _recentLessons = recent;
        _isInDanger = inDanger;
        _currentStreak = currentStreak;
        _level = level;
        _xp = xp;
        _dueReviewCount = dueReviews;
        _mentorMessage = mentorMessage;
        _recommendedCourse = recommendedCourse;
        _isLoading = false;
      });

      _checkDailyLoginReward();

      if (_isInDanger) {
        _showStreakFreezeDialog();
      }

      _checkAndShowWeeklyReport();

      _checkRateApp();
      _checkCloudRestore(context);
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _checkDailyLoginReward() async {
    if (!mounted) return;
    final shouldShow = await DailyRewardService.instance.shouldShowLoginReward();
    if (!shouldShow || !mounted) return;

    final newStreak = await StreakService.instance.getCurrentStreak();
    await DailyRewardService.instance.claimLoginReward();
    if (!mounted) return;

    String bonusText = '';
    if (newStreak == 7) {
      bonusText = '\n🎉 مكافأة 7 أيام: +10 عملات!';
    } else if (newStreak == 30) {
      bonusText = '\n🏆 مكافأة 30 يوماً: +20 عملات!';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => DailyRewardDialog(
        title: '🔥 يوم $newStreak متتالي!',
        description: 'نشاطك اليومي يبني نجاحك الكبير!',
        rewardText: '+5 عملات\n+10 XP$bonusText',
        icon: newStreak >= 7 ? Remix.fire_fill : Remix.sun_fill,
        onClaim: () {},
      ),
    );
  }

  void _checkAndShowWeeklyReport() async {
    if (_user == null) return;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    if (now.weekday == DateTime.monday) {
      final lastShown = prefs.getString('last_weekly_report_date') ?? '';
      final todayStr = "${now.year}-${now.month}-${now.day}";
      
      if (lastShown != todayStr) {
        await prefs.setString('last_weekly_report_date', todayStr);
        
        if (!mounted) return;
        
        // Fetch some real-ish stats for the report
        // For now using user xp and a calculated lessons count
        final lessonsCount = (_xp / 15).floor() + 2; // Mock calculation for demo
        
        showDialog(
          context: context,
          builder: (context) => WeeklyReportDialog(
            lessonsCompleted: lessonsCount,
            xpEarned: _xp,
            streakDays: _currentStreak,
            globalRank: "1,234",
          ),
        );
      }
    }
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

  Future<void> _checkRateApp() async {
    if (!mounted) return;
    final shouldShow = await RateAppService.instance.shouldShowRateDialog();
    if (shouldShow && mounted) {
      RateAppService.instance.showRateDialog(context);
    }
  }

  Future<void> _checkCloudRestore(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey('cloud_restored')) return;
      final hasBackup = await CloudBackupService.instance.hasCloudBackup();
      if (!hasBackup || !mounted) return;
      final backupData = await CloudBackupService.instance.restoreFromCloud();
      if (backupData == null) return;
      final success = await CloudBackupService.instance.applyBackupData(backupData);
      if (success) {
        await prefs.setBool('cloud_restored', true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('☁️ تمت استعادة بياناتك السحابية تلقائياً'), backgroundColor: AppTheme.successGreen, behavior: SnackBarBehavior.floating),
          );
        }
      }
    } catch (_) {}
  }

  void _showStreakFreezeDialog() async {
    // ... (keeping other methods)
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;
        final screenWidth = MediaQuery.of(context).size.width;
        final bannerHeight = screenWidth > 600 ? 280.0 : 220.0;

        if (_isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient,
            ),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: _loadData,
                color: AppTheme.accentGold,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroBanner(context, bannerHeight)
                        .animate().fadeIn(duration: 600.ms).slideY(begin: -0.1, end: 0),
                    
                    _buildMainStatsCard(context)
                        .animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: _buildMentorCard(context)
                          .animate().fadeIn(delay: 125.ms).slideY(begin: 0.1, end: 0),
                    ),

                    if (_recommendedCourse != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                        child: _buildRecommendationCard(context)
                            .animate().fadeIn(delay: 135.ms).slideY(begin: 0.1, end: 0),
                      ),

                    _buildHomeSearchBar(context)
                        .animate().fadeIn(delay: 150.ms).slideY(begin: 0.1, end: 0),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: _buildSectionTitle(context, 'استئناف التعلم', icon: Remix.play_list_2_line)
                                .animate().fadeIn(delay: 200.ms),
                          ),
                          const SizedBox(height: 16),
                          _buildRecentLessons(context)
                               .animate().fadeIn(delay: 300.ms).slideX(begin: 0.1, end: 0),

                          if (_dueReviewCount > 0) ...[
                            const SizedBox(height: 24),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: _buildReviewSection(context)
                                  .animate().fadeIn(delay: 350.ms).slideX(begin: 0.1, end: 0),
                            ),
                          ],
                          const SizedBox(height: 32),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLearningPathSection(context)
                                    .animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
                                
                                const SizedBox(height: 32),
                                
                                AdBannerWidget()
                                    .animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.95, 0.95)),
                                
                                const SizedBox(height: 32),
                                
                                _buildSectionTitle(context, 'أدوات وموارد', icon: Remix.tools_line)
                                    .animate().fadeIn(delay: 600.ms),
                                const SizedBox(height: 16),
                                _buildToolsResources(context)
                                    .animate().fadeIn(delay: 700.ms).slideY(begin: 0.1, end: 0),
                                
                                const SizedBox(height: 48),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      },
    );
  }

  Widget _buildHomeSearchBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: GlassCard(
        onTap: () => context.push('/learn'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(Remix.search_2_line, color: Colors.white38, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'ابحث عن لغة، تقنية، مجال...',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: isDark ? Colors.white38 : Colors.black38),
              ),
            ),
            const Icon(Remix.mic_line, color: AppTheme.accentGold, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildMentorCard(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: AppTheme.accentGold.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Remix.user_star_fill, color: AppTheme.accentGold, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _mentorMessage,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(BuildContext context) {
    final course = _recommendedCourse!;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _parseColor(course.colorHex).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                course.title.substring(0, 1),
                style: TextStyle(
                  color: _parseColor(course.colorHex),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(course.reason, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(course.description, style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => context.push('/course', extra: course.courseId),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.accentGold,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              backgroundColor: AppTheme.accentGold.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('ابدأ الآن', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return AppTheme.accentGold;
    }
  }

  Widget _buildRecentLessons(BuildContext context) {
    if (_recentLessons.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              const Icon(Remix.rocket_2_fill, color: AppTheme.accentGold, size: 40),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ابدأ رحلتك التعليمية الآن!', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => context.go('/learn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.accentGold,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: const Text('تصفح المسارات'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _recentLessons.length,
        itemBuilder: (context, index) {
          final lesson = _recentLessons[index];
          // We assume progress is handled elsewhere, here we just show lesson info.
          // For a real progress bar, we'd need progress data for each lesson.
          // For now, let's show a placeholder progress.
          return Container(
            width: 200,
            margin: const EdgeInsets.only(left: 16),
            child: GlassCard(
              padding: EdgeInsets.zero,
              onTap: () => context.push('/lesson-detail', extra: lesson.id),
              child: Container(
                decoration: BoxDecoration(
                  gradient: _getGradientForCourse(lesson.courseId),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(Remix.play_circle_fill, color: Colors.white, size: 24),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            lesson.title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'استمر في التقدم...',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    _buildProgressBar(0.6), // Placeholder
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ignore: unused_element
  IconData _getLanguageIcon(String courseId) {
    if (courseId.contains('python')) return Remix.terminal_box_line;
    if (courseId.contains('javascript')) return Remix.javascript_line;
    if (courseId.contains('java')) return Remix.java_line;
    if (courseId.contains('cpp')) return Remix.cpu_line;
    if (courseId.contains('dart')) return Remix.terminal_box_line;
    return Remix.code_box_line;
  }

  Widget _buildReviewSection(BuildContext context) {
    return GlassCard(
      onTap: () {
        context.push('/library');
      },
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Remix.refresh_line, color: Colors.blueAccent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('مراجعة الدروس', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  'لديك $_dueReviewCount مراجعة مستحقة اليوم',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12, color: Colors.blueAccent),
                ),
              ],
            ),
          ),
          const Icon(Remix.arrow_left_s_line, color: Colors.white38, size: 20),
        ],
      ),
    );
  }

  Widget _buildProgressBar(double progress) {
    return Stack(
      children: [
        Container(
          height: 6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Container(
          height: 6,
          width: 168 * progress, // 200 - 32 (padding) = 168
          decoration: BoxDecoration(
            gradient: AppTheme.goldGradient,
            borderRadius: BorderRadius.circular(3),
            boxShadow: [
              BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.3), blurRadius: 4),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner(BuildContext context, double height) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
            child: _buildResponsiveImage('assets/images/hero_banner.png', double.infinity, height),
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32)),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withValues(alpha: 0.9), Colors.transparent],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: BlocBuilder<AuthBloc, AuthState>(
              builder: (context, authState) {
                String name = 'app_name'.tr();
                if (authState is Authenticated) {
                  name = authState.user['displayName'] ?? name;
                }
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Theme.of(context).textTheme.displayLarge?.copyWith(color: Colors.white)),
                    const SizedBox(height: 4),
                    Text('app_tagline'.tr(), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                  ],
                );
              },
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () => GoRouter.of(context).push('/settings'),
                icon: const Icon(Remix.settings_line, color: AppTheme.accentGold),
              ).animate(onPlay: (controller) => controller.repeat())
               .shimmer(delay: 2.seconds, duration: 1.5.seconds),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, {IconData? icon}) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppTheme.accentGold, size: 24),
          const SizedBox(width: 8),
        ],
        Text(title, style: Theme.of(context).textTheme.headlineLarge),
      ],
    );
  }

  Widget _buildMainStatsCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: GlassCard(
        child: SizedBox(
          height: 80,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem(context, Remix.fire_fill, Colors.orange, _currentStreak.toString(), 'يوم'),
              _buildVerticalDivider(),
              _buildStatItem(context, Remix.star_fill, AppTheme.accentGold, _xp.toString(), 'XP'),
              _buildVerticalDivider(),
              _buildStatItem(context, Remix.medal_fill, Colors.purpleAccent, _level.toString(), 'Level'),
              _buildVerticalDivider(),
              _buildStatItem(context, Remix.coin_fill, AppTheme.accentGold, (_user?.coins ?? 0).toString(), 'Coins'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, Color color, String value, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, height: 1.2)),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withValues(alpha: 0.1),
    );
  }

  Widget _buildLearningPathSection(BuildContext context) {
    final courses = [
      {'name': 'Python', 'icon': Remix.terminal_box_line, 'color': Colors.green, 'id': 'python'},
      {'name': 'JavaScript', 'icon': Remix.javascript_line, 'color': Colors.yellow, 'id': 'javascript'},
      {'name': 'TypeScript', 'icon': Remix.code_box_line, 'color': Colors.blueAccent, 'id': 'typescript'},
      {'name': 'Java', 'icon': Remix.java_line, 'color': Colors.orange, 'id': 'java'},
      {'name': 'C++', 'icon': Remix.cpu_line, 'color': Colors.blue, 'id': 'cpp'},
      {'name': 'C#', 'icon': Remix.window_line, 'color': Colors.purple, 'id': 'csharp'},
      {'name': 'Dart', 'icon': Remix.terminal_box_line, 'color': Colors.lightBlue, 'id': 'dart'},
      {'name': 'Go', 'icon': Remix.server_line, 'color': Colors.cyan, 'id': 'go'},
      {'name': 'Rust', 'icon': Remix.settings_5_line, 'color': Colors.deepOrange, 'id': 'rust'},
      {'name': 'Kotlin', 'icon': Remix.android_line, 'color': Colors.green, 'id': 'kotlin'},
      {'name': 'Swift', 'icon': Remix.apple_line, 'color': Colors.orange, 'id': 'swift'},
      {'name': 'Ruby', 'icon': Remix.code_line, 'color': Colors.redAccent, 'id': 'ruby'},
      {'name': 'PHP', 'icon': Remix.file_code_line, 'color': Colors.indigo, 'id': 'php'},
      {'name': 'SQL', 'icon': Remix.database_2_line, 'color': Colors.purple, 'id': 'sql'},
      {'name': 'HTML & CSS', 'icon': Remix.html5_line, 'color': Colors.red, 'id': 'html_css'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'ماذا تتعلم اليوم؟', icon: Remix.compass_3_line),
        const SizedBox(height: 16),
        SizedBox(
          height: 130,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              return Container(
                width: 140,
                margin: const EdgeInsets.only(left: 16), // Mission 1
                child: GlassCard(
                  padding: EdgeInsets.zero,
                  onTap: () {
                    final id = course['id'] as String;
                    const suffix = '_course';
                    final simpleId = id.endsWith(suffix) ? id.substring(0, id.length - suffix.length) : id;
                    GoRouter.of(context).push('/course/$simpleId');
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: _getGradientForCourse(course['id'] as String),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(course['icon'] as IconData, color: Colors.white, size: 44)
                            .animate(onPlay: (controller) => controller.repeat())
                            .scale(delay: (index * 200).ms, duration: 2.seconds, begin: const Offset(1, 1), end: const Offset(1.05, 1.05)),
                        const SizedBox(height: 8),
                        Text(
                          course['name'] as String,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 16, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ignore: unused_element
  Widget _buildContinueLearning(BuildContext context) {
    if (_lastProgress == null) return const SizedBox.shrink();
    
    return GlassCard(
      onTap: () => GoRouter.of(context).push('/learn'),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.3), width: 2),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: _buildResponsiveImage('assets/images/${_lastProgress!.language.toLowerCase()}_course.png', 70, 70),
            ),
          ),
          const SizedBox(width: 16), // Mission 1
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_lastProgress!.lastLessonTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(
                      height: 8,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    AnimatedContainer(
                      duration: 1.seconds,
                      height: 8,
                      width: (MediaQuery.of(context).size.width - 150) * (_lastProgress!.progressPercent / 100),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.3), blurRadius: 4),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Remix.play_circle_fill, color: AppTheme.accentGold, size: 40)
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(duration: 1.5.seconds),
        ],
      ),
    );
  }

  Widget _buildToolsResources(BuildContext context) {
    final resources = [
      {'title': 'المكتبة 📚', 'desc': 'كتب برمجية مجانية ومدفوعة', 'img': 'assets/images/ebooks_banner.png', 'route': '/ebooks'},
      {'title': 'بودكاست 🎙️', 'desc': 'استمع لأفضل البودكاست', 'img': 'assets/images/podcasts_banner.png', 'route': '/podcasts'},
      {'title': 'أخبار 📰', 'desc': 'آخر أخبار التكنولوجيا', 'img': 'assets/images/news_banner.png', 'route': '/news'},
      {'title': 'وظائف 💼', 'desc': 'فرص عمل للمبرمجين', 'img': 'assets/images/jobs_banner.png', 'route': '/jobs'},
    ];

    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: resources.length,
        itemBuilder: (context, index) {
          final res = resources[index];
          return Container(
            width: 180,
            margin: const EdgeInsets.only(left: 16), // Mission 1
            child: GlassCard(
              padding: EdgeInsets.zero,
              onTap: () => GoRouter.of(context).push(res['route']!),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                      child: _buildResponsiveImage(res['img']!, 180, double.infinity),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(res['title']!, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 15)),
                          const SizedBox(height: 4),
                          Text(res['desc']!, style: Theme.of(context).textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResponsiveImage(String path, double width, double height) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          decoration: const BoxDecoration(gradient: AppTheme.goldGradient),
          child: const Center(child: Icon(Remix.image_line, color: Colors.white, size: 30)),
        );
      },
    );
  }
}
