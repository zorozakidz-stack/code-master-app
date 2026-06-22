import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:remixicon/remixicon.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/theme.dart';
import '../../config/dependencies.dart';
import '../../data/models/user_model.dart';
import '../../data/models/achievement_model.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/achievement_repository.dart';
import '../../data/datasources/local/database_helper.dart';
import '../../data/models/course_certificate.dart';
import '../../services/certificate_service.dart';
import 'certificate_screen.dart';
import '../widgets/share_card.dart';
import '../widgets/progress_share_card.dart';
import '../widgets/glass_card.dart';
import '../widgets/ad_banner.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';
import '../bloc/settings/settings_event.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/auth/auth_event.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserModel? _user;
  List<AchievementModel> _achievements = [];
  List<CourseCertificate> _certificates = [];
  bool _isLoading = true;
  int _totalLessonsCompleted = 0;
  int _totalStudyMinutes = 0;
  double _quizAverage = 0;
  int _badgesEarned = 0;
  final GlobalKey _achievementKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = await sl<UserRepository>().getUser();
      final achievements = await sl<AchievementRepository>().getAllAchievements();
      final db = await DatabaseHelper.instance.database;

      int completedLessons = 0;
      int totalStudyMinutes = 0;
      double quizAverage = 0;
      int quizCount = 0;

      if (db != null) {
        final countResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM lessons WHERE is_completed = 1');
        completedLessons = (countResult.isNotEmpty ? countResult.first['cnt'] as int? : 0) ?? 0;

        final durationResult = await db.rawQuery('SELECT SUM(duration_minutes) as total FROM lessons WHERE is_completed = 1');
        totalStudyMinutes = (durationResult.isNotEmpty ? durationResult.first['total'] as int? : 0) ?? 0;

        final certResult = await db.rawQuery('SELECT score, total FROM certificates');
        if (certResult.isNotEmpty) {
          double totalScore = 0;
          for (final row in certResult) {
            final s = (row['score'] as int?) ?? 0;
            final t = (row['total'] as int?) ?? 1;
            totalScore += (s / t) * 100;
            quizCount++;
          }
          quizAverage = totalScore / quizCount;
        }
      }

      final certs = await CertificateService.instance.getAllCertificates();

      final unlockedBadges = achievements.where((a) => a.isUnlocked).length;

      setState(() {
        _user = user;
        _achievements = achievements;
        _certificates = certs;
        _totalLessonsCompleted = completedLessons;
        _totalStudyMinutes = totalStudyMinutes;
        _quizAverage = quizAverage;
        _badgesEarned = unlockedBadges;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateName(String newName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_display_name', newName);
    
    final db = await DatabaseHelper.instance.database;
    await db?.update(
      'users',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [_user?.id ?? '1'],
    );

    _loadData();
  }

  void _showEditNameDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(32),
        title: Text('تعديل الاسم', style: Theme.of(context).textTheme.titleLarge),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'أدخل الاسم الجديد',
            hintStyle: const TextStyle(color: Colors.white38),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.accentGold.withValues(alpha: 0.3))),
            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.accentGold, width: 2)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: () {
              _updateName(controller.text);
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;

        if (_isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.accentGold)));
        }

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: _loadData,
                color: AppTheme.accentGold,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Column(
                  children: [
                    _buildProfileHeader()
                        .animate().fadeIn(duration: 800.ms).slideY(begin: -0.1, end: 0),
                    const SizedBox(height: 32),
                    _buildStatsRow()
                        .animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 32),
                    _buildDetailedStats()
                        .animate().fadeIn(delay: 225.ms),
                    const SizedBox(height: 32),
                    _buildCertificatesSection()
                        .animate().fadeIn(delay: 250.ms),
                    const SizedBox(height: 32),
                    _buildStudyBuddyCard()
                        .animate().fadeIn(delay: 250.ms),
                    const SizedBox(height: 32),
                    _buildQuickSettings(context, state)
                        .animate().fadeIn(delay: 300.ms),
                    const SizedBox(height: 32),
                    _buildStreakCalendar()
                        .animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 32),
                    _buildAchievementsGrid()
                        .animate().fadeIn(delay: 500.ms),
                    const SizedBox(height: 32),
                    const AdBannerWidget(),
                    const SizedBox(height: 32),
                    _buildProfileMenu(context)
                        .animate().fadeIn(delay: 600.ms),
                    const SizedBox(height: 100),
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

  Widget _buildProfileHeader() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String name = _user?.name ?? 'Anonymous';
        String email = _user?.email ?? 'Level ${_user?.level ?? 1}';
        String? photoUrl;
        bool isGuest = true;

        if (state is Authenticated) {
          name = state.user['displayName'] ?? name;
          email = state.user['email'] ?? email;
          photoUrl = state.user['photoUrl'];
          isGuest = state.user['isGuest'] ?? false;
        }

        return Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle, 
                    border: Border.all(color: AppTheme.accentGold.withValues(alpha: 0.3), width: 2),
                    boxShadow: [
                      BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.2), blurRadius: 20, spreadRadius: -5),
                    ],
                  ),
                  child: BlocBuilder<SettingsBloc, SettingsState>(
                    builder: (context, state) {
                      if (state.dataSaverEnabled) {
                        return CircleAvatar(
                          radius: 64,
                          backgroundColor: Colors.white10,
                          child: Icon(Remix.user_line, color: Colors.white38, size: 40),
                        );
                      }
                      return CircleAvatar(
                        radius: 64,
                        backgroundColor: Colors.white10,
                        backgroundImage: photoUrl != null 
                            ? NetworkImage(photoUrl) 
                            : NetworkImage('https://api.dicebear.com/7.x/avataaars/svg?seed=${name}') as ImageProvider,
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isGuest ? Colors.grey : AppTheme.successGreen, 
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.surfaceDark, width: 2),
                  ),
                  child: Icon(isGuest ? Remix.user_line : Remix.check_line, color: Colors.white, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(isGuest ? 'ضيف' : name, style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _showEditNameDialog(isGuest ? 'ضيف' : name),
                  icon: const Icon(Remix.edit_2_line, size: 24, color: AppTheme.accentGold),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: () => _shareProgress(context),
                  icon: const Icon(Remix.share_line, size: 22, color: AppTheme.accentGold),
                  tooltip: 'مشاركة التقدم',
                ),
              ],
            ),
            Text(isGuest ? 'guest@codemaster.com' : email, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white54)),
          ],
        );
      },
    );
  }

  Widget _buildCertificatesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'الشهادات (${_certificates.length})', Remix.award_fill),
        const SizedBox(height: 16),
        if (_certificates.isEmpty)
          GlassCard(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Column(
                children: [
                  Icon(Remix.award_line, size: 48, color: Colors.white24),
                  const SizedBox(height: 8),
                  const Text('لم تحصل على شهادات بعد', style: TextStyle(color: Colors.white38)),
                  const Text('أكمل مساراً تعليمياً كاملاً للحصول على شهادة', style: TextStyle(color: Colors.white24, fontSize: 12)),
                ],
              ),
            ),
          )
        else
          ...List.generate(_certificates.length, (i) {
            final c = _certificates[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CertificateScreen(certificate: c))),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppTheme.accentGold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Remix.award_fill, color: AppTheme.accentGold, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.courseName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(c.completionDate, style: TextStyle(fontSize: 12, color: Colors.white54)),
                        ],
                      ),
                    ),
                    Icon(Remix.arrow_left_s_line, color: Colors.white24),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildStudyBuddyCard() {
    final streak = _user?.streak ?? 0;
    final xp = _user?.xp ?? 0;
    final unlockedCount = _achievements.where((a) => a.isUnlocked).length;
    
    int retentionScore = 65 + (streak * 3) + (unlockedCount * 4);
    if (retentionScore > 100) retentionScore = 100;

    String recommendation = "الحفاظ على استمرارية الدراسة يومياً يسرع تعلمك بمعدل 4 أضعاف! ابدأ بحل درس جديد اليوم.";
    if (streak >= 3) {
      recommendation = "أنت تبلي بلاءً حسناً! معدل استمراريتك رائع ومستوى تذكرك للمعلومات في تزايد مستمر.";
    } else if (xp > 500) {
      recommendation = "مستوى برمجتك مذهل! لقد تخطيت 500 نقطة خبرة بنجاح، استمر بفتح الأوسمة لتتوج رحلتك.";
    } else if (unlockedCount >= 2) {
      recommendation = "أنت صائد جوائز حقيقي! واصل إنهاء التحديات اليومية لفتح أوسمة برونزية ومصقولة جديدة.";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'المستشار السلوكي الذكي (Study Buddy) 🤖', Remix.brain_line),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Remix.brain_fill, color: AppTheme.accentGold, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('معدل الاستيعاب والتركيز 🧠', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                        const SizedBox(height: 4),
                        Text('يتم احتسابه محلياً بناءً على استمراريتك وإنجازاتك.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54)),
                      ],
                    ),
                  ),
                  Text('$retentionScore%', style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: AppTheme.accentGold)),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                height: 8,
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4)),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: 800.ms,
                      width: (MediaQuery.of(context).size.width - 96) * (retentionScore / 100),
                      decoration: BoxDecoration(
                        gradient: AppTheme.goldGradient,
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.3), blurRadius: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(color: Colors.white.withValues(alpha: 0.05), height: 32),
              Text('التوصية السلوكية المخصصة لك:', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.accentGold, fontSize: 14)),
              const SizedBox(height: 8),
              Text(
                recommendation,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70, height: 1.6),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(child: _buildStatCard(_user?.xp.toString() ?? '0', 'XP', Remix.flashlight_fill)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard(_user?.streak.toString() ?? '0', 'أيام', Remix.fire_fill)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard(_achievements.where((a) => a.isUnlocked).length.toString(), 'وسام', Remix.medal_fill)),
      ],
    );
  }

  Widget _buildDetailedStats() {
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(context, 'إحصائيات تفصيلية', Remix.bar_chart_2_line),
          const SizedBox(height: 20),
          _buildStatRow(context, Remix.book_3_fill, 'الدروس المكتملة', '$_totalLessonsCompleted', Colors.blueAccent),
          const SizedBox(height: 12),
          _buildStatRow(context, Remix.star_fill, 'إجمالي XP', '${_user?.xp ?? 0}', AppTheme.accentGold),
          const SizedBox(height: 12),
          _buildStatRow(context, Remix.medal_fill, 'المستوى الحالي', '${_user?.level ?? 1}', Colors.purpleAccent),
          const SizedBox(height: 12),
          _buildStatRow(context, Remix.coin_fill, 'العملات', '${_user?.coins ?? 0}', AppTheme.accentGold),
          const SizedBox(height: 12),
          _buildStatRow(context, Remix.fire_fill, 'أيام متتالية', '${_user?.streak ?? 0}', Colors.orange),
          const SizedBox(height: 12),
          _buildStatRow(context, Remix.time_line, 'وقت الدراسة (تقريبي)', '$_totalStudyMinutes دقيقة', Colors.cyanAccent),
          const SizedBox(height: 12),
          _buildStatRow(context, Remix.award_fill, 'متوسط الاختبارات', '${_quizAverage.toStringAsFixed(1)}%', Colors.greenAccent),
          const SizedBox(height: 12),
          _buildStatRow(context, Remix.trophy_fill, 'الأوسمة', '$_badgesEarned', Colors.amber),
        ],
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70))),
        Text(value, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStatCard(String val, String label, IconData icon) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.accentGold, size: 28),
          const SizedBox(height: 8),
          Text(val, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.accentGold)),
          Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white54)),
        ],
      ),
    );
  }

  Widget _buildStreakCalendar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'نشاط الأسبوع الحالي', Remix.calendar_check_line),
        const SizedBox(height: 16),
        GlassCard(
          padding: const EdgeInsets.all(24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
              bool isActive = index < (_user?.streak ?? 0) % 7;
              return Column(
                children: [
                  Text(days[index], style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white54)),
                  const SizedBox(height: 12),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isActive ? AppTheme.accentGold : Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                      boxShadow: isActive ? [BoxShadow(color: AppTheme.accentGold.withValues(alpha: 0.3), blurRadius: 10)] : null,
                    ),
                    child: Center(
                      child: Icon(
                        isActive ? Remix.fire_fill : Remix.checkbox_blank_circle_line,
                        size: 18,
                        color: isActive ? Colors.black : Colors.white10,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.accentGold, size: 24),
        const SizedBox(width: 12),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
      ],
    );
  }

  Widget _buildQuickSettings(BuildContext context, SettingsState state) {
    return GlassCard(
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(Remix.moon_clear_line, color: AppTheme.accentGold),
            title: Text('dark_mode'.tr(), style: Theme.of(context).textTheme.titleMedium),
            trailing: Switch(
              activeColor: AppTheme.accentGold,
              value: state.themeMode == ThemeMode.dark,
              onChanged: (v) {
                context.read<SettingsBloc>().add(ChangeThemeMode(v ? ThemeMode.dark : ThemeMode.light));
              },
            ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.05), height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(Remix.global_line, color: AppTheme.accentGold),
            title: Text('language'.tr(), style: Theme.of(context).textTheme.titleMedium),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.locale.languageCode.toUpperCase(), style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                const Icon(Remix.arrow_left_s_line, color: Colors.white24, size: 24),
              ],
            ),
            onTap: () {
              final nextLocale = state.locale.languageCode == 'ar' ? const Locale('en') : const Locale('ar');
              context.read<SettingsBloc>().add(ChangeLanguage(nextLocale));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _buildSectionHeader(context, 'الأوسمة والإنجازات (25)', Remix.trophy_line)),
            IconButton(
              onPressed: _shareAchievements,
              icon: const Icon(Remix.share_line, color: AppTheme.accentGold, size: 22),
              tooltip: 'مشاركة الإنجازات',
            ),
          ],
        ),
        const SizedBox(height: 16),
        RepaintBoundary(
          key: _achievementKey,
          child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemCount: _achievements.length,
          itemBuilder: (context, index) {
            final a = _achievements[index];
            final color = _parseColor(a.colorHex);

            return GlassCard(
              padding: const EdgeInsets.all(8),
              borderColor: a.isUnlocked ? color.withValues(alpha: 0.5) : Colors.white10,
              child: Stack(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: a.isUnlocked ? color.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: a.isUnlocked ? color : Colors.white10,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            _getIconData(a.iconName),
                            color: a.isUnlocked ? color : Colors.white24,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        a.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: a.isUnlocked ? Colors.white : Colors.white24,
                        ),
                      ),
                      if (!a.isUnlocked) ...[
                        const Spacer(),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: a.progress,
                            backgroundColor: Colors.white10,
                            valueColor: AlwaysStoppedAnimation<Color>(color.withValues(alpha: 0.5)),
                            minHeight: 3,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (!a.isUnlocked)
                    const Positioned(
                      top: 0,
                      right: 0,
                      child: Icon(Remix.lock_line, size: 14, color: Colors.white24),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      ],
    );
  }

  Future<void> _shareAchievements() async {
    try {
      final boundary = _achievementKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/achievements_share.png');
      await file.writeAsBytes(byteData.buffer.asUint8List());

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'إنجازاتي في Code Master!\n${_badgesEarned}/${_achievements.length} وسام - المستوى ${_user?.level ?? 1}',
        ),
      );
    } catch (_) {}
  }

  Future<void> _shareProgress(BuildContext context) async {
    final key = GlobalKey();
    final name = _user?.name ?? 'مستخدم';
    final achievementsUnlocked = _achievements.where((a) => a.isUnlocked).length;
    final streak = _user?.streak ?? 0;
    final level = _user?.level ?? 1;
    final xp = _user?.xp ?? 0;

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          content: RepaintBoundary(
            key: key,
            child: ProgressShareCard(
              userName: name,
              level: level,
              xp: xp,
              completedLessons: _totalLessonsCompleted,
              streak: streak,
              badgesCount: achievementsUnlocked,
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
                  text: '🏆 هذا تقدمي في Code Master! المستوى $level, $_totalLessonsCompleted درس, $streak يوم متتالي, $achievementsUnlocked وسام',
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

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (e) {
      return AppTheme.accentGold;
    }
  }

  IconData _getIconData(String name) {
    switch (name) {
      case 'vip_crown_fill': return Remix.vip_crown_fill;
      case 'sword_fill': return Remix.sword_fill;
      case 'book_3_fill': return Remix.book_3_fill;
      case 'flashlight_fill': return Remix.flashlight_fill;
      case 'target_fill': return Remix.focus_2_fill;
      case 'medal_fill': return Remix.medal_fill;
      case 'flag_2_fill': return Remix.flag_2_fill;
      case 'user_heart_fill': return Remix.user_heart_fill;
      case 'fire_fill': return Remix.fire_fill;
      case 'sun_fill': return Remix.sun_fill;
      case 'moon_fill': return Remix.moon_fill;
      case 'python_fill': return Remix.code_box_fill;
      case 'javascript_fill': return Remix.terminal_box_fill;
      case 'shield_keyhole_fill': return Remix.shield_keyhole_fill;
      case 'gamepad_fill': return Remix.gamepad_fill;
      case 'briefcase_fill': return Remix.briefcase_fill;
      case 'chat_heart_fill': return Remix.chat_heart_fill;
      case 'user_star_fill': return Remix.user_star_fill;
      case 'share_fill': return Remix.share_fill;
      case 'team_fill': return Remix.team_fill;
      case 'pen_nib_fill': return Remix.pen_nib_fill;
      case 'flag_line': return Remix.flag_line;
      case 'fire_line': return Remix.fire_line;
      case 'award_line': return Remix.award_line;
      case 'medal_line': return Remix.medal_line;
      default: return Remix.medal_fill;
    }
  }

  Widget _buildProfileMenu(BuildContext context) {
    return Column(
      children: [
        _buildMenuItem(context, 'اكسب كوينز 💰', Remix.copper_coin_line, () => GoRouter.of(context).push('/earn-coins')),
        _buildMenuItem(context, 'settings'.tr(), Remix.settings_5_line, () => GoRouter.of(context).push('/settings')),
        _buildMenuItem(context, 'مركز المساعدة', Remix.questionnaire_line, () {}),
        _buildMenuItem(context, 'تسجيل الخروج', Remix.logout_circle_r_line, () {
          context.read<AuthBloc>().add(Logout());
          GoRouter.of(context).go('/login');
        }, color: AppTheme.errorRed),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, String title, IconData icon, VoidCallback onTap, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: color ?? AppTheme.accentGold, size: 28),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.bold)),
          trailing: Icon(Remix.arrow_left_s_line, color: color?.withValues(alpha: 0.5) ?? Colors.white24, size: 24),
        ),
      ),
    );
  }
}
